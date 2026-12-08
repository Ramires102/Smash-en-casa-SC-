# ==============================================================================
# LeafShieldProjectile — Anillo Lanzado de Leaf Shield (Mega Man Down B x2)
# ==============================================================================
class_name LeafShieldProjectile
extends Projectile

var _ring: Node3D = null

func _ready() -> void:
	super._ready()
	_build_visual()
	var sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(480.0, 920.0, 0.14, 0.32)
	if sfx:
		AudioManager.play_sfx(sfx, 1.0)

func _process(delta: float) -> void:
	super._process(delta)
	if _ring and not is_time_frozen:
		_ring.rotate_z(18.0 * delta)

func _build_visual() -> void:
	if visual_3d == null:
		return
	for c in visual_3d.get_children():
		c.queue_free()
	_ring = Node3D.new()
	visual_3d.add_child(_ring)
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	leaf_mat.albedo_color = Color(0.22, 0.92, 0.36, 0.96)
	for i in range(4):
		var ang: float = float(i) * (PI * 0.5)
		var leaf := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.26, 0.42, 0.08)
		leaf.mesh = box
		leaf.position = Vector3(cos(ang) * 0.58, sin(ang) * 0.58, 0.0)
		leaf.rotation.z = ang
		leaf.material_override = leaf_mat
		_ring.add_child(leaf)
