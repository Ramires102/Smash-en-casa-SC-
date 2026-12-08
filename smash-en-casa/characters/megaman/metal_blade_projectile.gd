# ==============================================================================
# MetalBladeProjectile — Sierra Metálica en 8 Direcciones (Mega Man Neutral B)
# ==============================================================================
class_name MetalBladeProjectile
extends Projectile

var _spinner: Node3D = null

func _ready() -> void:
	super._ready()
	_build_visual()
	var sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(1100.0, 520.0, 0.10, 0.32)
	if sfx:
		AudioManager.play_sfx(sfx, 1.0)

func _process(delta: float) -> void:
	super._process(delta)
	if _spinner and not is_time_frozen:
		_spinner.rotate_z(24.0 * delta)

func _build_visual() -> void:
	if visual_3d == null:
		return
	for c in visual_3d.get_children():
		c.queue_free()
	_spinner = Node3D.new()
	visual_3d.add_child(_spinner)

	var metal_mat := StandardMaterial3D.new()
	metal_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	metal_mat.albedo_color = Color(0.82, 0.92, 1.0, 1.0)

	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.28
	cyl.bottom_radius = 0.28
	cyl.height = 0.05
	disc.mesh = cyl
	disc.rotation.x = PI * 0.5
	disc.material_override = metal_mat
	_spinner.add_child(disc)

	var rim_mat := StandardMaterial3D.new()
	rim_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim_mat.albedo_color = Color(0.25, 0.78, 1.0, 1.0)
	for i in range(6):
		var tooth := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.12, 0.66, 0.04)
		tooth.mesh = box
		tooth.rotation.z = float(i) * (PI / 3.0)
		tooth.material_override = rim_mat
		_spinner.add_child(tooth)
