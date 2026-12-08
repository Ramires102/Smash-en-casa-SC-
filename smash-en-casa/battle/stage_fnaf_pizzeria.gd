# ==============================================================================
# StageFnafPizzeria — Freddy Fazbear's Pizza (Inspirado en Freddy SSJ3 / FNAF)
# ==============================================================================
# Pizzería nocturna temática de FNAF: piso ajedrezado, Show Stage con
# cortinas violetas y estrellas doradas, mesas de fiesta, oficina de seguridad
# con monitor CRT y ventilador giratorio, y ducto de ventilación superior.
# ==============================================================================
class_name StageFnafPizzeria
extends Stage

var _office_fan: Node3D = null
var _crt_screen: MeshInstance3D = null
var _ceiling_spot: OmniLight3D = null

func _ready() -> void:
	super._ready()
	_build_visuals()

func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(_office_fan):
		_office_fan.rotate_z(delta * 14.0)
	if is_instance_valid(_crt_screen):
		var flicker := 0.85 + 0.15 * sin(_anim_time * 31.0) * cos(_anim_time * 17.0)
		_crt_screen.scale.y = 0.96 + 0.04 * flicker
	if is_instance_valid(_ceiling_spot):
		# Parpadeo sutil estilo 12 AM sin oscurecer a los luchadores
		var buzz := sin(_anim_time * 23.0) * sin(_anim_time * 7.0)
		_ceiling_spot.light_energy = 2.1 if buzz > -0.78 else 0.7

func _build_visuals() -> void:
	var vis := Node3D.new()
	vis.name = "Visuals3D"
	add_child(vis)

	var tile_white := StageVisualUpgrader._make_mat(Color(0.88, 0.86, 0.84), 0.1, 0.35)
	var tile_black := StageVisualUpgrader._make_mat(Color(0.08, 0.08, 0.10), 0.1, 0.4)
	var wall_dark := StageVisualUpgrader._make_mat(Color(0.14, 0.11, 0.18), 0.05, 0.8)
	var red_curtain := StageVisualUpgrader._make_mat(Color(0.45, 0.08, 0.58), 0.05, 0.75)
	var red_trim := StageVisualUpgrader._make_mat(Color(0.85, 0.14, 0.18), 0.2, 0.4)
	var gold_ssj3 := StageVisualUpgrader._make_mat(Color(1.0, 0.82, 0.18), 0.6, 0.25, Color(1.0, 0.78, 0.12), 1.8)
	var neon_pink := StageVisualUpgrader._make_mat(Color(1.0, 0.22, 0.65), 0.1, 0.2, Color(1.0, 0.20, 0.60), 2.3)
	var neon_cyan := StageVisualUpgrader._make_mat(Color(0.20, 0.90, 1.0), 0.1, 0.2, Color(0.20, 0.88, 1.0), 2.1)
	var metal_vent := StageVisualUpgrader._make_mat(Color(0.32, 0.35, 0.40), 0.8, 0.35)
	var wood_stage := StageVisualUpgrader._make_mat(Color(0.28, 0.16, 0.09), 0.05, 0.65)

	# Piso principal (21m de ancho = 588px / 28): baldosas blanco y negro + franja roja/dorada
	StageVisualUpgrader._add_box(vis, Vector3(21.0, 0.85, 4.0), Vector3(0.0, -0.45, 0.0), wall_dark)
	StageVisualUpgrader._add_box(vis, Vector3(21.2, 0.12, 4.1), Vector3(0.0, -0.06, 0.0), red_trim)
	var tiles := 18
	var tw := 21.0 / float(tiles)
	for i in range(tiles):
		var tx := -10.5 + tw * (float(i) + 0.5)
		StageVisualUpgrader._add_box(vis, Vector3(tw - 0.02, 0.05, 3.85), Vector3(tx, 0.01, 0.0), tile_white if (i % 2 == 0) else tile_black)

	# Plataformas: Mesas de fiesta laterales + Ducto de ventilación superior
	# Izquierda (-6.75, 3.0)
	_build_party_platform(vis, Vector3(-6.75, 3.0, 0.0), 4.0, tile_white, red_trim, gold_ssj3)
	# Derecha (6.75, 4.0)
	_build_party_platform(vis, Vector3(6.75, 4.0, 0.0), 4.0, tile_white, neon_cyan, gold_ssj3)
	# Ducto superior (0.0, 6.75)
	StageVisualUpgrader._add_box(vis, Vector3(4.6, 0.38, 2.8), Vector3(0.0, 6.60, 0.0), metal_vent)
	StageVisualUpgrader._add_box(vis, Vector3(4.7, 0.06, 2.9), Vector3(0.0, 6.79, 0.0), neon_pink)
	for vx in [-1.6, -0.8, 0.0, 0.8, 1.6]:
		StageVisualUpgrader._add_box(vis, Vector3(0.18, 0.24, 2.85), Vector3(vx, 6.60, 0.0), tile_black)

	# Fondo: Pared de la Pizzería con franja ajedrezada FNAF
	StageVisualUpgrader._add_box(vis, Vector3(32.0, 14.0, 0.4), Vector3(0.0, 4.5, -7.8), wall_dark)
	for i in range(24):
		var bx := -12.0 + float(i) * 1.04
		StageVisualUpgrader._add_box(vis, Vector3(0.95, 0.55, 0.1), Vector3(bx, 2.4, -7.55), tile_white if (i % 2 == 0) else tile_black)
		StageVisualUpgrader._add_box(vis, Vector3(0.95, 0.55, 0.1), Vector3(bx, 1.85, -7.55), tile_black if (i % 2 == 0) else tile_white)
	StageVisualUpgrader._add_box(vis, Vector3(26.0, 0.15, 0.12), Vector3(0.0, 2.75, -7.52), red_trim)

	# Show Stage (Centro-Izquierda del fondo)
	StageVisualUpgrader._add_box(vis, Vector3(8.5, 0.8, 2.4), Vector3(-3.2, 0.4, -6.2), wood_stage)
	# Cortinas violetas con estrellas doradas
	StageVisualUpgrader._add_box(vis, Vector3(2.1, 6.4, 0.5), Vector3(-6.4, 3.6, -6.0), red_curtain)
	StageVisualUpgrader._add_box(vis, Vector3(2.1, 6.4, 0.5), Vector3(0.0, 3.6, -6.0), red_curtain)
	StageVisualUpgrader._add_box(vis, Vector3(8.6, 1.2, 0.6), Vector3(-3.2, 6.6, -5.9), red_curtain)
	# Cartel luminoso arriba del Show Stage + Estrella dorada SSJ3
	StageVisualUpgrader._add_box(vis, Vector3(5.6, 1.15, 0.2), Vector3(-3.2, 8.1, -6.2), tile_black)
	StageVisualUpgrader._add_box(vis, Vector3(5.2, 0.85, 0.24), Vector3(-3.2, 8.1, -6.15), neon_pink)
	StageVisualUpgrader._add_box(vis, Vector3(0.85, 0.85, 0.25), Vector3(-3.2, 5.2, -6.2), gold_ssj3, Vector3(0, 0, 45))

	# Cajas de regalo / Party props cerca del Show Stage
	StageVisualUpgrader._add_box(vis, Vector3(0.9, 0.9, 0.9), Vector3(-8.8, 0.45, -5.6), neon_pink)
	StageVisualUpgrader._add_box(vis, Vector3(0.95, 0.18, 0.95), Vector3(-8.8, 0.92, -5.6), gold_ssj3)
	StageVisualUpgrader._add_box(vis, Vector3(0.75, 0.75, 0.75), Vector3(-7.7, 0.38, -5.4), neon_cyan)

	# Oficina de Seguridad (Derecha del fondo)
	StageVisualUpgrader._add_box(vis, Vector3(5.4, 5.6, 0.25), Vector3(6.8, 2.8, -6.8), tile_black)
	# Marco metálico de puerta de seguridad
	StageVisualUpgrader._add_box(vis, Vector3(1.6, 4.6, 0.35), Vector3(4.2, 2.3, -6.3), metal_vent)
	# Escritorio + Monitor CRT con estática + Ventilador giratorio
	StageVisualUpgrader._add_box(vis, Vector3(3.4, 0.22, 1.4), Vector3(7.2, 1.4, -5.8), wood_stage)
	StageVisualUpgrader._add_box(vis, Vector3(1.1, 0.85, 0.7), Vector3(6.6, 1.95, -5.8), metal_vent)
	_crt_screen = StageVisualUpgrader._add_box(vis, Vector3(0.88, 0.62, 0.12), Vector3(6.6, 1.95, -5.42), neon_cyan)

	var fan_hub := Node3D.new()
	fan_hub.position = Vector3(8.0, 1.95, -5.6)
	vis.add_child(fan_hub)
	StageVisualUpgrader._add_cyl(fan_hub, 0.12, 0.16, 0.4, Vector3(0, -0.25, 0), tile_black, 8)
	_office_fan = Node3D.new()
	_office_fan.position = Vector3(0, 0.05, 0.1)
	fan_hub.add_child(_office_fan)
	StageVisualUpgrader._add_box(_office_fan, Vector3(0.65, 0.12, 0.04), Vector3.ZERO, metal_vent)
	StageVisualUpgrader._add_box(_office_fan, Vector3(0.12, 0.65, 0.04), Vector3.ZERO, metal_vent)

	# Luz de techo atmosférica
	_ceiling_spot = OmniLight3D.new()
	_ceiling_spot.position = Vector3(-3.2, 6.2, -3.5)
	_ceiling_spot.light_color = Color(1.0, 0.82, 0.45)
	_ceiling_spot.light_energy = 2.1
	_ceiling_spot.omni_range = 16.0
	vis.add_child(_ceiling_spot)

func _build_party_platform(parent: Node3D, pos: Vector3, width: float, top_mat: StandardMaterial3D, trim_mat: StandardMaterial3D, star_mat: StandardMaterial3D) -> void:
	StageVisualUpgrader._add_box(parent, Vector3(width, 0.22, 2.7), pos + Vector3(0, -0.11, 0), top_mat)
	StageVisualUpgrader._add_box(parent, Vector3(width + 0.12, 0.08, 2.8), pos, trim_mat)
	StageVisualUpgrader._add_box(parent, Vector3(0.35, 0.35, 2.85), pos + Vector3(0, -0.12, 0), star_mat, Vector3(0, 0, 45))
