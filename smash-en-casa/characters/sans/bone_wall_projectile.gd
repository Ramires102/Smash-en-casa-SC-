# ==============================================================================
# BoneWallProjectile — Muro Vertical de Huesos Azul/Naranja (Sans Down Special)
# ==============================================================================
# Proyectil alto que ocupa toda la altura vertical de la pantalla/escenario pero
# es angosto horizontalmente. Aparece en el borde izquierdo o derecho según la
# posición de Sans en la arena y barre horizontalmente hacia el lado opuesto.
#   - AZUL: No moverse. Quien se mueva al atravesarlo recibe daño una vez y el hueso desaparece.
#   - NARANJA: Moverse. Quien esté quieto al atravesarlo recibe daño una vez y el hueso desaparece.
#   - Afecta tanto a rivales como al propio Sans.
# ==============================================================================
class_name BoneWallProjectile
extends Projectile

enum BoneColor {
	BLUE,
	ORANGE
}

const BONE_SFX: AudioStream = preload("res://assets/audio/sfx/undertale_bone.wav")
const WALL_HEIGHT_M: float = 19.2
const MOVE_SPEED_THRESHOLD: float = 18.0

var bone_color: BoneColor = BoneColor.BLUE
var _has_triggered: bool = false

func _ready() -> void:
	destroy_on_hit = false
	bone_color = BoneColor.BLUE if randi() % 2 == 0 else BoneColor.ORANGE
	super._ready()
	_build_wall_visual()
	if BONE_SFX:
		AudioManager.play_sfx(BONE_SFX, 0.85 if bone_color == BoneColor.BLUE else 1.05)
	Events.camera_shake_requested.emit(6.5)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not is_time_frozen and not _has_triggered:
		_check_bone_rule_overlaps()

func _sync_visual() -> void:
	if visual_3d:
		visual_3d.position = Utils.pos_2d_to_3d(global_position)
		# Mantener siempre vertical (sin rotar el muro cuando viaja a la izquierda)
		visual_3d.rotation = Vector3.ZERO

func _check_immediate_overlaps() -> void:
	_check_bone_rule_overlaps()

func _on_area_entered(_area: Area2D) -> void:
	_check_bone_rule_overlaps()

func _check_bone_rule_overlaps() -> void:
	if not monitoring or is_time_frozen or _has_triggered:
		return
	for area in get_overlapping_areas():
		if area is Hurtbox:
			var hurtbox_node: Hurtbox = area as Hurtbox
			var target_owner: Node2D = hurtbox_node.owner_character if hurtbox_node.owner_character != null else (hurtbox_node.get_parent() as Node2D)
			if target_owner == null or not is_instance_valid(target_owner):
				continue
			if _is_violating_bone_rule(hurtbox_node, target_owner):
				_has_triggered = true
				_process_projectile_hit(hurtbox_node, target_owner)
				queue_free()
				return

func _is_violating_bone_rule(hurtbox_node: Hurtbox, target: Node2D) -> bool:
	if hurtbox_node.current_state == Hurtbox.HurtboxState.INTANGIBLE or hurtbox_node.current_state == Hurtbox.HurtboxState.INVULNERABLE:
		return false
	var speed_len: float = target.velocity.length() if ("velocity" in target and target.velocity is Vector2) else 0.0
	var is_moving: bool = speed_len > MOVE_SPEED_THRESHOLD
	if bone_color == BoneColor.BLUE:
		return is_moving
	else:
		return not is_moving

func _process_projectile_hit(hurtbox_node: Hurtbox, target_owner: Node2D) -> void:
	var facing: float = signf(velocity.x) if absf(velocity.x) > 0.01 else (1.0 if cos(rotation) >= 0.0 else -1.0)
	var atk_name: String = attack_data.attack_name if attack_data else "Bone Wall"
	var impact: ImpactData = ImpactData.create_from_attack(
		current_swing_id,
		owner_character,
		target_owner,
		attack_data,
		_evaluate_projectile_damage(),
		atk_name,
		facing
	)
	hit_confirmed.emit(impact)
	hurtbox_node.receive_impact(impact)
	if is_instance_valid(owner_character) and target_owner != owner_character and owner_character.has_method("is_sans") and owner_character.is_sans():
		if is_instance_valid(target_owner) and target_owner.has_method("apply_karma"):
			target_owner.apply_karma(1.6, 2.5)

func _build_wall_visual() -> void:
	if visual_3d == null:
		return
	for child in visual_3d.get_children():
		child.queue_free()

	var is_blue: bool = (bone_color == BoneColor.BLUE)
	var main_col: Color = Color(0.08, 0.78, 1.0, 1.0) if is_blue else Color(1.0, 0.48, 0.06, 1.0)
	var aura_col: Color = Color(0.10, 0.82, 1.0, 0.36) if is_blue else Color(1.0, 0.52, 0.10, 0.36)

	var bone_mat := StandardMaterial3D.new()
	bone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bone_mat.albedo_color = main_col

	var aura_mat := StandardMaterial3D.new()
	aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	aura_mat.albedo_color = aura_col

	# Dos columnas delgadas de huesos altos lado a lado formando un muro estrecho y altísimo
	for x_off in [-0.18, 0.18]:
		var shaft := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.10
		cyl.bottom_radius = 0.10
		cyl.height = WALL_HEIGHT_M
		shaft.mesh = cyl
		shaft.material_override = bone_mat
		shaft.position = Vector3(x_off, 0.0, 0.0)
		visual_3d.add_child(shaft)

		for y_end in [-WALL_HEIGHT_M * 0.48, WALL_HEIGHT_M * 0.48]:
			for knob_x in [-0.10, 0.10]:
				var knob := MeshInstance3D.new()
				var sp := SphereMesh.new()
				sp.radius = 0.16
				sp.height = 0.32
				knob.mesh = sp
				knob.material_override = bone_mat
				knob.position = Vector3(x_off + knob_x, y_end, 0.0)
				visual_3d.add_child(knob)

	var aura := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.68, WALL_HEIGHT_M, 0.42)
	aura.mesh = box
	aura.material_override = aura_mat
	visual_3d.add_child(aura)
