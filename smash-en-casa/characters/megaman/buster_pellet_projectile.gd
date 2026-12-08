# ==============================================================================
# BusterPelletProjectile — Mega Buster (Pellets / Charge Shot)
# ==============================================================================
class_name BusterPelletProjectile
extends Projectile

func _ready() -> void:
	super._ready()
	_build_visual()
	var is_charge: bool = attack_data != null and attack_data.damage >= 9.0
	var sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(420.0 if is_charge else 760.0, 180.0 if is_charge else 340.0, 0.14 if is_charge else 0.07, 0.35)
	if sfx:
		AudioManager.play_sfx(sfx, 1.0)

func _build_visual() -> void:
	if visual_3d == null:
		return
	for c in visual_3d.get_children():
		c.queue_free()
	var is_charge: bool = attack_data != null and attack_data.damage >= 9.0
	var rad: float = 0.42 if is_charge else 0.16
	var col: Color = Color(0.18, 0.88, 1.0, 0.96) if is_charge else Color(1.0, 0.90, 0.20, 0.98)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	var sp := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = rad
	sph.height = rad * 2.0
	sp.mesh = sph
	sp.material_override = mat
	visual_3d.add_child(sp)
	if is_charge:
		var ring_mat := StandardMaterial3D.new()
		ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring_mat.albedo_color = Color(0.85, 0.98, 1.0, 0.75)
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.46
		tm.outer_radius = 0.56
		ring.mesh = tm
		ring.material_override = ring_mat
		ring.rotation.z = PI * 0.5
		visual_3d.add_child(ring)
		if collision_shape and collision_shape.shape is CircleShape2D:
			(collision_shape.shape as CircleShape2D).radius = 18.0
