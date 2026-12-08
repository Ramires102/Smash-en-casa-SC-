# ==============================================================================
# StageOrbitalElevator — Ascensor Orbital (Plataformas en Movimiento)
# ==============================================================================
# Núcleo central compacto rodeado de 4 plataformas móviles (AnimatableBody2D)
# sincronizadas con la física: 2 elevadores laterales, 1 lanzadera inferior
# para combate/recuperación por debajo y 1 lanzadera superior oscilante.
# ==============================================================================
class_name StageOrbitalElevator
extends Stage

@onready var moving_left_2d: AnimatableBody2D = get_node_or_null("StageColliders2D/MovingLeft")
@onready var moving_right_2d: AnimatableBody2D = get_node_or_null("StageColliders2D/MovingRight")
@onready var moving_bottom_2d: AnimatableBody2D = get_node_or_null("StageColliders2D/MovingBottom")
@onready var moving_top_2d: AnimatableBody2D = get_node_or_null("StageColliders2D/MovingTop")

var _m_left_3d: Node3D = null
var _m_right_3d: Node3D = null
var _m_bottom_3d: Node3D = null
var _m_top_3d: Node3D = null
var _orbital_ring: Node3D = null
var _phys_time: float = 0.0

func _ready() -> void:
	super._ready()
	_build_visuals()

func get_spawn_position(player_id: int) -> Vector2:
	match player_id:
		1: return Vector2(-85.0, -80.0)
		2: return Vector2(85.0, -80.0)
		3: return Vector2(-35.0, -80.0)
		4: return Vector2(35.0, -80.0)
		_: return Vector2(0.0, -80.0)

func _physics_process(delta: float) -> void:
	_phys_time += delta
	var y_l: float = -84.0 + sin(_phys_time * 1.35) * 56.0
	var y_r: float = -84.0 - sin(_phys_time * 1.35) * 56.0
	var x_bot: float = sin(_phys_time * 0.95) * 196.0
	var y_bot: float = 98.0
	var x_top: float = cos(_phys_time * 1.1) * 126.0
	var y_top: float = -182.0 + sin(_phys_time * 2.2) * 14.0

	if moving_left_2d: moving_left_2d.position = Vector2(-210.0, y_l)
	if moving_right_2d: moving_right_2d.position = Vector2(210.0, y_r)
	if moving_bottom_2d: moving_bottom_2d.position = Vector2(x_bot, y_bot)
	if moving_top_2d: moving_top_2d.position = Vector2(x_top, y_top)

	if _m_left_3d: _m_left_3d.position = Vector3(-210.0 / Constants.UNIT_SIZE, -y_l / Constants.UNIT_SIZE, 0.0)
	if _m_right_3d: _m_right_3d.position = Vector3(210.0 / Constants.UNIT_SIZE, -y_r / Constants.UNIT_SIZE, 0.0)
	if _m_bottom_3d: _m_bottom_3d.position = Vector3(x_bot / Constants.UNIT_SIZE, -y_bot / Constants.UNIT_SIZE, 0.0)
	if _m_top_3d: _m_top_3d.position = Vector3(x_top / Constants.UNIT_SIZE, -y_top / Constants.UNIT_SIZE, 0.0)

func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(_orbital_ring):
		_orbital_ring.rotate_z(delta * 0.06)

func _build_visuals() -> void:
	var vis := Node3D.new()
	vis.name = "Visuals3D"
	add_child(vis)

	var hull_dark := StageVisualUpgrader._make_mat(Color(0.14, 0.17, 0.24), 0.85, 0.3)
	var hull_light := StageVisualUpgrader._make_mat(Color(0.75, 0.80, 0.88), 0.65, 0.35)
	var thrust_orange := StageVisualUpgrader._make_mat(Color(1.0, 0.52, 0.12), 0.1, 0.2, Color(1.0, 0.45, 0.08), 2.4)
	var beacon_cyan := StageVisualUpgrader._make_mat(Color(0.20, 0.90, 1.0), 0.1, 0.2, Color(0.20, 0.88, 1.0), 2.2)
	var planet_mat := StageVisualUpgrader._make_mat(Color(0.18, 0.42, 0.78), 0.05, 0.75, Color(0.10, 0.25, 0.55), 0.35)

	# Núcleo central fijo (240px = 8.57m de ancho)
	StageVisualUpgrader._add_box(vis, Vector3(8.57, 0.85, 4.0), Vector3(0.0, -0.45, 0.0), hull_dark)
	StageVisualUpgrader._add_box(vis, Vector3(8.70, 0.10, 4.1), Vector3(0.0, -0.04, 0.0), beacon_cyan)
	# Propulsores debajo del núcleo
	for px in [-2.6, 2.6]:
		StageVisualUpgrader._add_cyl(vis, 0.65, 0.95, 1.1, Vector3(px, -1.35, 0.0), hull_light, 10)
		StageVisualUpgrader._add_cyl(vis, 0.45, 0.15, 0.9, Vector3(px, -2.25, 0.0), thrust_orange, 10)

	# 4 Plataformas móviles 3D
	_m_left_3d = _build_shuttle(vis, 4.0, hull_light, beacon_cyan, thrust_orange)
	_m_right_3d = _build_shuttle(vis, 4.0, hull_light, beacon_cyan, thrust_orange)
	_m_bottom_3d = _build_shuttle(vis, 4.6, hull_dark, thrust_orange, beacon_cyan)
	_m_top_3d = _build_shuttle(vis, 3.8, hull_light, beacon_cyan, thrust_orange)

	# Fondo orbital: Planeta lejano y anillo espacial
	var planet := MeshInstance3D.new()
	var pm := SphereMesh.new()
	pm.radius = 8.5
	pm.height = 17.0
	planet.mesh = pm
	planet.material_override = planet_mat
	planet.position = Vector3(-9.5, -5.0, -24.0)
	vis.add_child(planet)

	_orbital_ring = StageVisualUpgrader._add_torus(vis, 10.5, 11.0, Vector3(0.0, 2.0, -14.0), hull_light, Vector3(72, 18, 0))
	StageVisualUpgrader._add_box(vis, Vector3(0.2, 10.0, 0.2), Vector3(-7.5, 3.0, -1.8), hull_dark)
	StageVisualUpgrader._add_box(vis, Vector3(0.2, 10.0, 0.2), Vector3(7.5, 3.0, -1.8), hull_dark)

func _build_shuttle(parent: Node3D, width: float, body_mat: StandardMaterial3D, trim_mat: StandardMaterial3D, glow_mat: StandardMaterial3D) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	StageVisualUpgrader._add_box(n, Vector3(width, 0.24, 2.7), Vector3(0, -0.12, 0), body_mat)
	StageVisualUpgrader._add_box(n, Vector3(width + 0.12, 0.06, 2.8), Vector3(0, 0.0, 0), trim_mat)
	StageVisualUpgrader._add_box(n, Vector3(width * 0.45, 0.10, 1.4), Vector3(0, -0.26, 0), glow_mat)
	return n
