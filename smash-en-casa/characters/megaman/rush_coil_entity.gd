# ==============================================================================
# RushCoilEntity — Resorte Reutilizable de Rush (Mega Man Up Special)
# ==============================================================================
class_name RushCoilEntity
extends Area2D

const LIFETIME_SEC: float = 1.4
const BOUNCE_VELOCITY_Y: float = -15.5 * Constants.UNIT_SIZE

var _timer: float = LIFETIME_SEC
var _cooldown_per_char: Dictionary = {}
@onready var visual_3d: Node3D = get_node_or_null("Visual3D")

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	body_entered.connect(_on_body_entered)
	_build_rush_visual()
	if visual_3d:
		visual_3d.position = Utils.pos_2d_to_3d(global_position)

func _physics_process(delta: float) -> void:
	_timer -= delta
	for k in _cooldown_per_char.keys():
		_cooldown_per_char[k] -= delta
	if visual_3d:
		visual_3d.position = Utils.pos_2d_to_3d(global_position)
		visual_3d.position.y += sin(_timer * 14.0) * 0.04
	if _timer <= 0.0:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if not (body is Character):
		return
	var ch: Character = body as Character
	if _cooldown_per_char.get(ch.player_id, 0.0) > 0.0:
		return
	if ch.velocity.y >= -40.0:
		_cooldown_per_char[ch.player_id] = 0.28
		ch.velocity.y = BOUNCE_VELOCITY_Y
		ch.is_fast_falling = false
		if ch.state_machine and ch.state_machine.current_state:
			var st_name: String = ch.state_machine.current_state.name
			if st_name in ["Fall", "Idle", "Run"]:
				ch.state_machine.transition_to("Jump", {"is_air_jump": false})
		var sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(280.0, 760.0, 0.14, 0.42)
		if sfx:
			AudioManager.play_sfx(sfx, 1.0)

func _build_rush_visual() -> void:
	if visual_3d == null:
		return
	var red_mat := StandardMaterial3D.new()
	red_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red_mat.albedo_color = Color(0.95, 0.16, 0.16, 1.0)
	var white_mat := StandardMaterial3D.new()
	white_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white_mat.albedo_color = Color(0.96, 0.96, 1.0, 1.0)

	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.75, 0.38, 0.42)
	body.mesh = box
	body.material_override = red_mat
	visual_3d.add_child(body)

	var head := MeshInstance3D.new()
	var hbox := BoxMesh.new()
	hbox.size = Vector3(0.32, 0.30, 0.34)
	head.mesh = hbox
	head.position = Vector3(0.38, 0.18, 0.0)
	head.material_override = red_mat
	visual_3d.add_child(head)

	var coil := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.24
	cyl.bottom_radius = 0.16
	cyl.height = 0.22
	coil.mesh = cyl
	coil.position = Vector3(-0.04, 0.26, 0.0)
	coil.material_override = white_mat
	visual_3d.add_child(coil)
