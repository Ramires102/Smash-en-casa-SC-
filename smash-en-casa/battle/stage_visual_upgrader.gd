# ==============================================================================
# StageVisualUpgrader — Detalles 3D de alta calidad para los 3 mapas clásicos
# ==============================================================================
# Agrega geometría decorativa, luces secundarias y animaciones ambientales
# sutiles sin alterar en absoluto las colisiones 2D ni el diseño/ambientación.
# ==============================================================================
class_name StageVisualUpgrader
extends RefCounted

static func apply_details(stage: Stage, anim_nodes: Dictionary) -> void:
	var sname: String = stage.stage_name.to_lower()
	if "astral" in sname or "santuario" in sname:
		_upgrade_astral(stage, anim_nodes)
	elif "cibern" in sname or "cyber" in sname:
		_upgrade_cyber(stage, anim_nodes)
	elif "caldera" in sname or "volc" in sname:
		_upgrade_volcano(stage, anim_nodes)

static func _make_mat(albedo: Color, metallic: float = 0.2, roughness: float = 0.5, emission_col: Color = Color.BLACK, emission_energy: float = 0.0, alpha: float = 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(albedo.r, albedo.g, albedo.b, alpha)
	mat.metallic = metallic
	mat.roughness = roughness
	if alpha < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission_col
		mat.emission_energy_multiplier = emission_energy
	return mat

static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: StandardMaterial3D, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

static func _add_cyl(parent: Node3D, r_top: float, r_bot: float, height: float, pos: Vector3, mat: StandardMaterial3D, segs: int = 12, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = height
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

static func _add_torus(parent: Node3D, inner_r: float, outer_r: float, pos: Vector3, mat: StandardMaterial3D, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

# ==============================================================================
# 1. SANTUARIO ASTRAL — Anillos rúnicos, faroles flotantes y fragmentos
# ==============================================================================
static func _upgrade_astral(stage: Stage, anim_nodes: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "QualityDetails"
	stage.add_child(root)

	var gold_mat := _make_mat(Color(0.95, 0.78, 0.30), 0.85, 0.22, Color(0.95, 0.75, 0.25), 0.75)
	var stone_mat := _make_mat(Color(0.22, 0.26, 0.42), 0.15, 0.65)
	var rune_cyan := _make_mat(Color(0.45, 0.88, 1.0), 0.1, 0.2, Color(0.35, 0.85, 1.0), 2.2)
	var orb_pink := _make_mat(Color(1.0, 0.62, 0.82), 0.0, 0.2, Color(1.0, 0.52, 0.78), 2.4)

	# Anillo rúnico interior girando detrás del altar
	var inner_ring := _add_torus(root, 4.8, 5.1, Vector3(0.0, 2.2, -5.8), gold_mat, Vector3(90, 0, 0))
	anim_nodes["astral_inner_ring"] = inner_ring

	# Molduras doradas extra en las 3 plataformas flotantes (solo visual)
	var plat_positions := [Vector3(-5.5, 3.125, 0.0), Vector3(5.5, 3.125, 0.0), Vector3(0.0, 5.93, 0.0)]
	for p in plat_positions:
		_add_box(root, Vector3(4.15, 0.06, 2.6), p + Vector3(0, 0.12, 0), gold_mat)
		_add_box(root, Vector3(1.4, 0.05, 2.65), p + Vector3(0, -0.08, 0), rune_cyan)

	# Faroles / Orbes astrales flotantes a los costados
	var lantern_positions := [Vector3(-11.4, 1.6, -1.8), Vector3(11.4, 1.6, -1.8), Vector3(-9.2, 5.4, -3.5), Vector3(9.2, 5.4, -3.5)]
	var lanterns: Array[Node3D] = []
	for lp in lantern_positions:
		var l_node := Node3D.new()
		l_node.position = lp
		root.add_child(l_node)
		_add_cyl(l_node, 0.22, 0.14, 0.38, Vector3(0, -0.25, 0), stone_mat, 6)
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		orb.mesh = sm
		orb.material_override = orb_pink
		orb.position = Vector3(0, 0.12, 0)
		l_node.add_child(orb)
		_add_torus(l_node, 0.30, 0.35, Vector3(0, 0.12, 0), gold_mat, Vector3(72, 20, 0))
		lanterns.append(l_node)
	anim_nodes["astral_lanterns"] = lanterns

	# Fragmentos de piedra flotando en el fondo astral
	var shard_data := [
		[Vector3(-13.5, 3.5, -8.5), Vector3(0.9, 2.2, 0.9), Vector3(12, 25, -8)],
		[Vector3(13.8, 4.2, -9.0), Vector3(1.0, 2.5, 0.8), Vector3(-10, -18, 14)],
		[Vector3(-7.0, -2.5, -7.0), Vector3(1.1, 1.4, 1.1), Vector3(18, 10, 22)],
		[Vector3(7.5, -2.8, -7.2), Vector3(1.0, 1.6, 1.0), Vector3(-15, 30, -12)],
	]
	for sd in shard_data:
		_add_box(root, sd[1], sd[0], stone_mat, sd[2])

# ==============================================================================
# 2. CÁMARA CIBERNÉTICA — Grilla holográfica, monolitos LED y conductos
# ==============================================================================
static func _upgrade_cyber(stage: Stage, anim_nodes: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "QualityDetails"
	stage.add_child(root)

	var metal_mat := _make_mat(Color(0.06, 0.08, 0.14), 0.85, 0.25)
	var cyan_mat := _make_mat(Color(0.1, 0.9, 1.0), 0.2, 0.2, Color(0.1, 0.9, 1.0), 2.2)
	var mag_mat := _make_mat(Color(1.0, 0.15, 0.75), 0.2, 0.2, Color(1.0, 0.15, 0.75), 2.0)
	var grid_mat := _make_mat(Color(0.08, 0.55, 0.95), 0.0, 0.4, Color(0.05, 0.45, 0.9), 1.1, 0.35)

	# Grilla holográfica en perspectiva en el fondo
	for i in range(-6, 7):
		_add_box(root, Vector3(0.04, 14.0, 0.04), Vector3(float(i) * 2.4, 2.5, -9.5), grid_mat)
	for j in range(-2, 6):
		_add_box(root, Vector3(30.0, 0.04, 0.04), Vector3(0.0, float(j) * 2.0, -9.5), grid_mat)

	# Monolitos / Servidores de datos en el fondo con tiras LED
	var server_xs := [-11.5, -7.8, 7.8, 11.5]
	var leds: Array[MeshInstance3D] = []
	for sx in server_xs:
		_add_box(root, Vector3(1.8, 9.5, 1.2), Vector3(sx, 1.2, -6.5), metal_mat)
		for row in range(4):
			var led := _add_box(root, Vector3(1.3, 0.12, 0.08), Vector3(sx, -1.5 + float(row) * 1.4, -5.85), cyan_mat if (row % 2 == 0) else mag_mat)
			leds.append(led)
	anim_nodes["cyber_leds"] = leds

	# Conductos luminosos bajo el MainPlatform
	_add_box(root, Vector3(16.0, 0.28, 1.2), Vector3(0, -1.0, 0), metal_mat)
	_add_box(root, Vector3(14.0, 0.08, 1.3), Vector3(0, -1.0, 0), cyan_mat)
	_add_cyl(root, 0.45, 0.65, 1.2, Vector3(-6.5, -1.35, 0), metal_mat, 8)
	_add_cyl(root, 0.45, 0.65, 1.2, Vector3(6.5, -1.35, 0), metal_mat, 8)

	# Marcos neón en plataformas flotantes
	var plat_positions := [Vector3(-5.5, 3.125, 0.0), Vector3(5.5, 3.125, 0.0), Vector3(0.0, 5.93, 0.0)]
	for p in plat_positions:
		_add_box(root, Vector3(4.65, 0.05, 3.1), p + Vector3(0, 0.12, 0), cyan_mat)

# ==============================================================================
# 3. CALDERA ARDIENTE — Basalto, grietas de magma y lago de lava lejano
# ==============================================================================
static func _upgrade_volcano(stage: Stage, anim_nodes: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "QualityDetails"
	stage.add_child(root)

	var basalt_mat := _make_mat(Color(0.10, 0.09, 0.10), 0.15, 0.85)
	var magma_mat := _make_mat(Color(1.0, 0.42, 0.05), 0.0, 0.3, Color(1.0, 0.35, 0.04), 2.6)
	var lava_lake_mat := _make_mat(Color(0.95, 0.25, 0.03), 0.0, 0.4, Color(0.95, 0.22, 0.02), 1.4, 0.9)
	var iron_mat := _make_mat(Color(0.18, 0.16, 0.17), 0.75, 0.45)

	# Lago de lava lejano muy por debajo del escenario (solo visual)
	var lava_plane := _add_box(root, Vector3(52.0, 0.2, 26.0), Vector3(0.0, -10.5, -6.0), lava_lake_mat)
	anim_nodes["volcano_lava"] = lava_plane

	# Columnas basálticas y estalagmitas en el fondo
	var spires := [
		[Vector3(-12.5, -1.5, -7.2), 1.1, 1.7, 11.0],
		[Vector3(-8.2, -2.5, -8.5), 0.8, 1.4, 9.0],
		[Vector3(8.4, -2.2, -8.2), 0.9, 1.5, 9.5],
		[Vector3(12.8, -1.2, -7.0), 1.2, 1.8, 11.5],
		[Vector3(0.0, -3.5, -10.5), 1.5, 2.4, 12.0],
	]
	for sp in spires:
		_add_cyl(root, sp[1] * 0.45, sp[2], sp[3], sp[0], basalt_mat, 6)

	# Base rocosa inferior y grietas de magma bajo el MainPlatform
	_add_cyl(root, 7.8, 3.2, 2.2, Vector3(0.0, -1.4, 0.0), basalt_mat, 8)
	for gx in [-6.0, -2.5, 2.5, 6.0]:
		_add_box(root, Vector3(1.4, 0.08, 3.92), Vector3(gx, -0.22, 0.0), magma_mat, Vector3(0, 0, 12.0 if gx < 0 else -12.0))

	# Soportes de hierro volcánico bajo las 3 plataformas flotantes
	var plat_positions := [Vector3(-5.5, 3.125, 0.0), Vector3(5.5, 3.125, 0.0), Vector3(0.0, 5.93, 0.0)]
	for p in plat_positions:
		_add_box(root, Vector3(4.6, 0.06, 3.08), p + Vector3(0, -0.13, 0), magma_mat)
		_add_box(root, Vector3(0.28, 0.45, 2.6), p + Vector3(-1.8, -0.25, 0), iron_mat)
		_add_box(root, Vector3(0.28, 0.45, 2.6), p + Vector3(1.8, -0.25, 0), iron_mat)
