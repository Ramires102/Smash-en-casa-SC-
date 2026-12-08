# ==============================================================================
# StageJudgmentHall — Sala del Juicio (Inspirado en Sans / Undertale)
# ==============================================================================
# El Último Corredor: piso de mármol ajedrezado, pilares góticos, grandes
# ventanales con rayos de luz dorada en diagonal y plataformas asimétricas.
# ==============================================================================
class_name StageJudgmentHall
extends Stage

var _dust_motes: Array[Node3D] = []

func _ready() -> void:
	super._ready()
	_build_visuals()

func _process(delta: float) -> void:
	super._process(delta)
	for i in range(_dust_motes.size()):
		var m := _dust_motes[i]
		if is_instance_valid(m):
			m.position.y += sin(_anim_time * 0.9 + float(i) * 1.1) * delta * 0.14
			m.position.x += cos(_anim_time * 0.6 + float(i) * 0.7) * delta * 0.08

func _build_visuals() -> void:
	var vis := Node3D.new()
	vis.name = "Visuals3D"
	add_child(vis)

	var marble_light := StageVisualUpgrader._make_mat(Color(0.92, 0.86, 0.72), 0.1, 0.35)
	var marble_dark := StageVisualUpgrader._make_mat(Color(0.16, 0.12, 0.22), 0.15, 0.4)
	var gold_mat := StageVisualUpgrader._make_mat(Color(0.95, 0.72, 0.22), 0.8, 0.25, Color(0.95, 0.65, 0.15), 0.6)
	var pillar_mat := StageVisualUpgrader._make_mat(Color(0.28, 0.22, 0.30), 0.05, 0.75)
	var sunbeam_mat := StageVisualUpgrader._make_mat(Color(1.0, 0.85, 0.40), 0.0, 0.5, Color(1.0, 0.80, 0.30), 1.4, 0.18)
	var window_glow := StageVisualUpgrader._make_mat(Color(1.0, 0.88, 0.45), 0.0, 0.2, Color(1.0, 0.82, 0.35), 2.2)

	# Piso principal: 22m de ancho (-11m a +11m, coincide con 616px / 28)
	StageVisualUpgrader._add_box(vis, Vector3(22.0, 0.8, 4.0), Vector3(0.0, -0.45, 0.0), marble_dark)
	StageVisualUpgrader._add_box(vis, Vector3(22.2, 0.12, 4.1), Vector3(0.0, -0.06, 0.0), gold_mat)

	# Baldosas ajedrezadas en la superficie superior
	var tile_count := 16
	var tile_w := 22.0 / float(tile_count)
	for i in range(tile_count):
		var tx := -11.0 + tile_w * (float(i) + 0.5)
		var mat := marble_light if (i % 2 == 0) else marble_dark
		StageVisualUpgrader._add_box(vis, Vector3(tile_w - 0.03, 0.05, 3.85), Vector3(tx, 0.01, 0.0), mat)

	# Plataformas asimétricas (2 cornisas de pilar + 1 dintel alto)
	# Izquierda baja: (-182, -77) -> (-6.5, 2.75)
	_build_ledge_plat(vis, Vector3(-6.5, 2.75, 0.0), 4.2, gold_mat, marble_dark)
	# Derecha media: (168, -126) -> (6.0, 4.5)
	_build_ledge_plat(vis, Vector3(6.0, 4.5, 0.0), 4.2, gold_mat, marble_dark)
	# Centro-alto: (-28, -196) -> (-1.0, 7.0)
	_build_ledge_plat(vis, Vector3(-1.0, 7.0, 0.0), 3.6, gold_mat, marble_light)

	# Fondo: Columnas del Último Corredor y Ventanales con haces de luz
	var col_xs := [-10.5, -5.2, 0.0, 5.2, 10.5]
	for cx in col_xs:
		StageVisualUpgrader._add_box(vis, Vector3(1.15, 13.5, 1.15), Vector3(cx, 5.0, -5.8), pillar_mat)
		StageVisualUpgrader._add_box(vis, Vector3(1.45, 0.45, 1.45), Vector3(cx, 0.2, -5.8), gold_mat)
		StageVisualUpgrader._add_box(vis, Vector3(1.45, 0.45, 1.45), Vector3(cx, 11.2, -5.8), gold_mat)

	var win_xs := [-7.85, -2.6, 2.6, 7.85]
	for wx in win_xs:
		# Arco/marco del vitral dorado
		StageVisualUpgrader._add_box(vis, Vector3(2.4, 6.2, 0.15), Vector3(wx, 5.6, -7.2), window_glow)
		StageVisualUpgrader._add_box(vis, Vector3(2.7, 6.5, 0.12), Vector3(wx, 5.6, -7.28), marble_dark)
		# Haz de luz diagonal cayendo sobre el corredor
		StageVisualUpgrader._add_box(vis, Vector3(2.1, 10.5, 0.8), Vector3(wx + 1.2, 3.2, -4.2), sunbeam_mat, Vector3(0, 0, -24.0))

	# Motas de polvo dorado flotando
	var mote_mat := StageVisualUpgrader._make_mat(Color(1.0, 0.9, 0.5), 0.0, 0.2, Color(1.0, 0.85, 0.35), 2.5)
	for i in range(10):
		var m := StageVisualUpgrader._add_box(vis, Vector3(0.09, 0.09, 0.09), Vector3(-8.5 + float(i) * 1.9, 1.5 + float(i % 4) * 1.4, -2.5), mote_mat)
		_dust_motes.append(m)

func _build_ledge_plat(parent: Node3D, pos: Vector3, width: float, rim_mat: StandardMaterial3D, body_mat: StandardMaterial3D) -> void:
	StageVisualUpgrader._add_box(parent, Vector3(width, 0.24, 2.7), pos + Vector3(0, -0.12, 0), body_mat)
	StageVisualUpgrader._add_box(parent, Vector3(width + 0.14, 0.07, 2.8), pos, rim_mat)
