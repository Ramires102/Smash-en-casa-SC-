# ==============================================================================
# CrashBomberProjectile — Bomba Adhesiva con Temporizador (Mega Man Side B)
# ==============================================================================
class_name CrashBomberProjectile
extends Projectile

const STICK_DURATION: float = 1.2
const EXPLOSION_RADIUS_PX: float = 68.0

var _is_stuck: bool = false
var _stick_timer: float = STICK_DURATION
var _attached_target: Node2D = null
var _attached_offset: Vector2 = Vector2.ZERO
var _bomb_mesh: MeshInstance3D = null
var _bomb_mat: StandardMaterial3D = null

func _ready() -> void:
	destroy_on_hit = false
	collision_mask = 5 # Capa 4 (Hurtbox) + Capa 1 (Suelo/Plataformas)
	super._ready()
	body_entered.connect(_on_body_entered)
	_build_visual()
	var sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(580.0, 290.0, 0.10, 0.30)
	if sfx:
		AudioManager.play_sfx(sfx, 1.0)

func _physics_process(delta: float) -> void:
	if is_time_frozen:
		return
	if _is_stuck:
		if is_instance_valid(_attached_target):
			global_position = _attached_target.global_position + _attached_offset
		_stick_timer -= delta
		if _bomb_mat:
			var flash: bool = int(_stick_timer * 14.0) % 2 == 0
			_bomb_mat.albedo_color = Color(1.0, 0.95, 0.25) if flash else Color(1.0, 0.22, 0.12)
		if _stick_timer <= 0.0:
			_detonate()
		return
	super._physics_process(delta)

func _on_body_entered(_body: Node) -> void:
	if _is_stuck or is_time_frozen:
		return
	_is_stuck = true
	velocity = Vector2.ZERO
	monitoring = false

func _on_area_entered(area: Area2D) -> void:
	if _is_stuck or not monitoring or is_time_frozen:
		return
	if area is Hurtbox:
		var target_owner: Node2D = area.owner_character if area.owner_character != null else (area.get_parent() as Node2D)
		if target_owner != owner_character:
			_is_stuck = true
			_attached_target = target_owner
			_attached_offset = global_position - target_owner.global_position
			velocity = Vector2.ZERO
			# Golpe ligero de adhesión (3%)
			var stick_atk := AttackData.new()
			stick_atk.attack_name = "Crash Bomber Stick"
			stick_atk.damage = 3.0
			stick_atk.base_knockback = 2.0
			stick_atk.knockback_scaling = 5.0
			stick_atk.angle_degrees = 75.0
			var impact: ImpactData = ImpactData.create_from_attack(
				current_swing_id, owner_character, target_owner, stick_atk, 3.0, "Crash Bomber", signf(original_velocity.x)
			)
			area.receive_impact(impact)

func _detonate() -> void:
	Events.camera_shake_requested.emit(10.0)
	var boom_sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(220.0, 55.0, 0.25, 0.55)
	if boom_sfx:
		AudioManager.play_sfx(boom_sfx, 1.0)

	var parent_node: Node = get_parent()
	if parent_node:
		for ch in parent_node.get_children():
			if ch is Character and ch != owner_character and ch.visible:
				if ch.global_position.distance_to(global_position) <= EXPLOSION_RADIUS_PX:
					var hb: Hurtbox = ch.get_node_or_null("Hurtbox") as Hurtbox
					if hb:
						var facing: float = signf(ch.global_position.x - global_position.x)
						if is_zero_approx(facing):
							facing = 1.0
						var impact: ImpactData = ImpactData.create_from_attack(
							Hitbox.next_swing_id(), owner_character, ch, attack_data,
							attack_data.damage if attack_data else 11.0, "Crash Bomber Explosion", facing
						)
						hb.receive_impact(impact)
	queue_free()

func _build_visual() -> void:
	if visual_3d == null:
		return
	for c in visual_3d.get_children():
		c.queue_free()
	_bomb_mat = StandardMaterial3D.new()
	_bomb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bomb_mat.albedo_color = Color(1.0, 0.28, 0.14, 1.0)
	_bomb_mesh = MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.22
	sph.height = 0.44
	_bomb_mesh.mesh = sph
	_bomb_mesh.material_override = _bomb_mat
	visual_3d.add_child(_bomb_mesh)
