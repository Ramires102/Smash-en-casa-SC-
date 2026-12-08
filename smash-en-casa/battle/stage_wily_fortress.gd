# ==============================================================================
# StageWilyFortress — Fortaleza de Wily (Inspirado en Mega Man)
# ==============================================================================
# Laboratorio industrial eléctrico con bobinas Tesla, silueta de la torre
# de Wily con emblema "W", conductos de plasma y 2 elevadores móviles.
# ==============================================================================
class_name StageWilyFortress
extends Stage

@onready var elev_left_2d: AnimatableBody2D = get_node_or_null("StageColliders2D/ElevatorLeft")
@onready var elev_right_2d: AnimatableBody2D = get_node_or_null("StageColliders2D/ElevatorRight")

var _elev_left_3d: Node3D = null
var _elev_right_3d: Node3D = null
var _tesla_orbs: Array[MeshInstance3D] = []
var _phys_time: float = 0.0

const ELEV_BASE_Y_2D: float = -105.0
const ELEV_AMP_2D: float = 42.0
const ELEV_SPEED: float = 1.45

func _ready() -> void:
	super._ready()
	_build_visuals()

func _physics_process(delta: float) -> void:
	_phys_time += delta
	var y_l_2d: float = ELEV_BASE_Y_2D + sin(_phys_time * ELEV_SPEED) * ELEV_AMP_2D
	var y_r_2d: float = ELEV_BASE_Y_2D - sin(_phys_time * ELEV_SPEED) * ELEV_AMP_2D

	if elev_left_2d:
		elev_left_2d.position.y = y_l_2d
	if elev_right_2d:
		elev_right_2d.position.y = y_r_2d
	if _elev_left_3d:
		_elev_left_3d.position.y = -y_l_2d / Constants.UNIT_SIZE
	if _elev_right_3d:
		_elev_right_3d.position.y = -y_r_2d / Constants.UNIT_SIZE

func _process(delta: float) -> void:
	super._process(delta)
	for i in range(_tesla_orbs.size()):
		var orb := _tesla_orbs[i]
		if is_instance_valid(orb):
			var s := 0.92 + 0.16 * sin(_anim_time * 9.0 + float(i) * 2.1)
			orb.scale = Vector3.ONE * s

func _build_visuals() -> void:
	var vis := Node3D.new()
	vis.name = "Visuals3D"
	add_child(vis)

	var steel_dark := StageVisualUpgrader._make_mat(Color(0.11, 0.14, 0.20), 0.85, 0.3)
	var steel_mid := StageVisualUpgrader._make_mat(Color(0.22, 0.27, 0.36), 0.75, 0.35)
	var cyan_glow := StageVisualUpgrader._make_mat(Color(0.15, 0.88, 1.0), 0.1, 0.2, Color(0.15, 0.85, 1.0), 2.3)
	var red_glow := StageVisualUpgrader._make_mat(Color(1.0, 0.22, 0.22), 0.1, 0.2, Color(1.0, 0.18, 0.18), 2.2)
	var yellow_hazard := StageVisualUpgrader._make_mat(Color(0.95, 0.75, 0.12), 0.4, 0.4)
	var castle_dark := StageVisualUpgrader._make_mat(Color(0.06, 0.08, 0.14), 0.4, 0.6)

	# Plataforma principal (20m de ancho)
	StageVisualUpgrader._add_box(vis, Vector3(20.0, 0.85, 4.0), Vector3(0.0, -0.45, 0.0), steel_dark)
	StageVisualUpgrader._add_box(vis, Vector3(20.2, 0.10, 4.1), Vector3(0.0, -0.04, 0.0), cyan_glow)
	# Franjas industriales amarillas en los bordes
	for sx in [-8.5, -5.0, 5.0, 8.5]:
		StageVisualUpgrader._add_box(vis, Vector3(1.6, 0.04, 3.95), Vector3(sx, 0.02, 0.0), yellow_hazard)
	# Núcleo de plasma debajo
	StageVisualUpgrader._add_cyl(vis, 1.5, 0.8, 1.8, Vector3(0.0, -1.6, 0.0), steel_mid, 8)
	StageVisualUpgrader._add_box(vis, Vector3(14.0, 0.16, 1.4), Vector3(0.0, -1.1, 0.0), cyan_glow)

	# Plataforma superior fija (0, 6.5) -> (0, -182)
	StageVisualUpgrader._add_box(vis, Vector3(4.4, 0.24, 2.8), Vector3(0.0, 6.38, 0.0), steel_mid)
	StageVisualUpgrader._add_box(vis, Vector3(4.5, 0.07, 2.9), Vector3(0.0, 6.50, 0.0), cyan_glow)

	# 2 Elevadores laterales móviles (sincronizados en _physics_process)
	_elev_left_3d = _build_elevator_mesh(vis, Vector3(-7.0, 3.75, 0.0), steel_mid, red_glow, cyan_glow)
	_elev_right_3d = _build_elevator_mesh(vis, Vector3(7.0, 3.75, 0.0), steel_mid, red_glow, cyan_glow)

	# Rieles verticales de fondo para los elevadores
	StageVisualUpgrader._add_box(vis, Vector3(0.25, 6.5, 0.25), Vector3(-7.0, 3.8, -1.6), steel_dark)
	StageVisualUpgrader._add_box(vis, Vector3(0.25, 6.5, 0.25), Vector3(7.0, 3.8, -1.6), steel_dark)

	# Fondo: Torre / Fortaleza de Wily + Emblema "W" iluminado
	StageVisualUpgrader._add_box(vis, Vector3(7.0, 11.5, 1.5), Vector3(0.0, 4.5, -10.5), castle_dark)
	StageVisualUpgrader._add_box(vis, Vector3(4.2, 3.5, 1.5), Vector3(0.0, 11.2, -10.5), castle_dark)
	# Emblema "W" estilizado en el frente de la torre
	StageVisualUpgrader._add_box(vis, Vector3(0.32, 2.1, 0.15), Vector3(-1.05, 7.6, -9.65), red_glow, Vector3(0, 0, 12))
	StageVisualUpgrader._add_box(vis, Vector3(0.32, 1.5, 0.15), Vector3(-0.35, 7.35, -9.65), red_glow, Vector3(0, 0, -16))
	StageVisualUpgrader._add_box(vis, Vector3(0.32, 1.5, 0.15), Vector3(0.35, 7.35, -9.65), red_glow, Vector3(0, 0, 16))
	StageVisualUpgrader._add_box(vis, Vector3(0.32, 2.1, 0.15), Vector3(1.05, 7.6, -9.65), red_glow, Vector3(0, 0, -12))

	# Bobinas Tesla gemelas
	for tx in [-10.2, 10.2]:
		StageVisualUpgrader._add_cyl(vis, 0.55, 0.85, 6.5, Vector3(tx, 1.8, -6.5), steel_dark, 10)
		StageVisualUpgrader._add_torus(vis, 0.85, 1.05, Vector3(tx, 4.4, -6.5), steel_mid, Vector3(90, 0, 0))
		StageVisualUpgrader._add_torus(vis, 0.70, 0.90, Vector3(tx, 5.0, -6.5), cyan_glow, Vector3(90, 0, 0))
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.65
		sm.height = 1.3
		orb.mesh = sm
		orb.material_override = cyan_glow
		orb.position = Vector3(tx, 5.8, -6.5)
		vis.add_child(orb)
		_tesla_orbs.append(orb)

func _build_elevator_mesh(parent: Node3D, pos: Vector3, body_mat: StandardMaterial3D, trim_mat: StandardMaterial3D, glow_mat: StandardMaterial3D) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	StageVisualUpgrader._add_box(n, Vector3(4.0, 0.24, 2.7), Vector3(0, -0.12, 0), body_mat)
	StageVisualUpgrader._add_box(n, Vector3(4.1, 0.06, 2.8), Vector3(0, 0.0, 0), glow_mat)
	StageVisualUpgrader._add_box(n, Vector3(1.2, 0.10, 2.75), Vector3(0, -0.26, 0), trim_mat)
	return n
