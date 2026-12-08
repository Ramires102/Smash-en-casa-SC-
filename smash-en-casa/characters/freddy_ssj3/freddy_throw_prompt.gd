# ==============================================================================
# FreddyThrowPrompt — Indicador Visual de Elección de Lanzamiento (Up-Special)
# ==============================================================================
# Muestra un menú táctico in-world alrededor de Freddy SSJ3 cuando conecta su
# Teletransporte Estático (Up-Special):
#   - 4 Flechas direccionales holográficas / animatrónicas (Arriba, Abajo, Izq, Der).
#   - Contador numérico superior con tiempo restante (5.0s inicial).
#   - Resalta visualmente la flecha según el stick/WASD del jugador que controla a Freddy.
# ==============================================================================
class_name FreddyThrowPrompt
extends Node2D

signal direction_selected(direction_name: String)
signal timeout_expired

const TOTAL_TIME: float = 5.0
const PROMPT_RADIUS: float = 68.0

var time_remaining: float = TOTAL_TIME
var is_active: bool = true
var highlighted_dir: String = ""
var owner_player_id: int = 1

var _font: Font = null
var _pulse_timer: float = 0.0

func _ready() -> void:
	z_index = 100
	_font = ThemeDB.fallback_font
	if ResourceLoader.exists("res://ui/Fondos de texto/kamikaze_condensed.tres"):
		_font = load("res://ui/Fondos de texto/kamikaze_condensed.tres")

func setup(p_id: int, duration_sec: float = TOTAL_TIME) -> void:
	owner_player_id = p_id
	time_remaining = duration_sec
	is_active = true
	queue_redraw()

func set_highlight(dir_name: String) -> void:
	if highlighted_dir != dir_name:
		highlighted_dir = dir_name
		queue_redraw()

func _process(delta: float) -> void:
	if not is_active:
		return
	_pulse_timer += delta * 6.0
	queue_redraw()

func update_time(remaining: float) -> void:
	time_remaining = maxf(0.0, remaining)
	queue_redraw()

func dismiss() -> void:
	is_active = false
	queue_free()

func _draw() -> void:
	if not is_active:
		return

	# Círculo holográfico sutil alrededor de Freddy
	var ring_col := Color(1.0, 0.78, 0.15, 0.35 + sin(_pulse_timer) * 0.10)
	draw_arc(Vector2.ZERO, PROMPT_RADIUS, 0, TAU, 36, ring_col, 2.5)
	draw_arc(Vector2.ZERO, PROMPT_RADIUS + 4.0, 0, TAU, 36, Color(1.0, 0.85, 0.2, 0.15), 1.0)

	# 4 Flechas direccionales: Up, Down, Left, Right
	_draw_directional_arrow(Vector2(0, -PROMPT_RADIUS + 6.0), "up", -PI * 0.5)
	_draw_directional_arrow(Vector2(0, PROMPT_RADIUS - 6.0), "down", PI * 0.5)
	_draw_directional_arrow(Vector2(-PROMPT_RADIUS + 6.0, 0), "left", PI)
	_draw_directional_arrow(Vector2(PROMPT_RADIUS - 6.0, 0), "right", 0.0)

	# Indicador de tiempo superior (por encima de la flecha superior)
	var timer_center := Vector2(0, -PROMPT_RADIUS - 38.0)
	_draw_timer_display(timer_center)

func _draw_directional_arrow(pos: Vector2, dir_name: String, rot_rad: float) -> void:
	var is_highlighted: bool = (highlighted_dir == dir_name)
	var arrow_scale: float = 1.35 if is_highlighted else 1.0
	var col_fill: Color = Color(0.20, 0.92, 1.0, 0.95) if is_highlighted else Color(1.0, 0.80, 0.15, 0.80)
	var col_outline: Color = Color(1.0, 1.0, 1.0, 1.0) if is_highlighted else Color(0.12, 0.08, 0.02, 1.0)

	# Geometría de flecha gruesa
	var pts: PackedVector2Array = [
		Vector2(14.0, 0.0) * arrow_scale,
		Vector2(-4.0, -11.0) * arrow_scale,
		Vector2(-4.0, -5.0) * arrow_scale,
		Vector2(-14.0, -5.0) * arrow_scale,
		Vector2(-14.0, 5.0) * arrow_scale,
		Vector2(-4.0, 5.0) * arrow_scale,
		Vector2(-4.0, 11.0) * arrow_scale,
	]

	# Rotar y trasladar puntos
	var xformed: PackedVector2Array = []
	for p in pts:
		var rx: float = p.x * cos(rot_rad) - p.y * sin(rot_rad)
		var ry: float = p.x * sin(rot_rad) + p.y * cos(rot_rad)
		xformed.append(pos + Vector2(rx, ry))

	draw_colored_polygon(xformed, col_fill)
	draw_polyline(xformed + PackedVector2Array([xformed[0]]), col_outline, 2.5)

	# Brillo eléctrico si está seleccionada
	if is_highlighted:
		var glow_pts: PackedVector2Array = []
		for p in xformed:
			glow_pts.append(p + (p - pos).normalized() * 3.0)
		draw_polyline(glow_pts + PackedVector2Array([glow_pts[0]]), Color(0.4, 0.95, 1.0, 0.5), 3.0)

func _draw_timer_display(pos: Vector2) -> void:
	var box_w: float = 110.0
	var box_h: float = 34.0
	var rect := Rect2(pos.x - box_w * 0.5, pos.y - box_h * 0.5, box_w, box_h)

	# Fondo oscuro y borde dorado
	var bg_col := Color(0.08, 0.06, 0.02, 0.88)
	var border_col := Color(1.0, 0.78, 0.15, 0.95) if time_remaining > 1.5 else Color(1.0, 0.25, 0.25, 0.95)
	draw_rect(rect, bg_col, true)
	draw_rect(rect, border_col, false, 2.0)

	# Barra de progreso temporal al pie de la caja
	var ratio: float = clampf(time_remaining / TOTAL_TIME, 0.0, 1.0)
	var bar_w: float = (box_w - 6.0) * ratio
	var bar_rect := Rect2(rect.position.x + 3.0, rect.end.y - 4.0, bar_w, 2.5)
	draw_rect(bar_rect, border_col, true)

	# Texto con fuente personalizada o estándar
	var time_str: String = "%.1fs" % time_remaining
	var title_str: String = "¡LANZAR!" if highlighted_dir != "" else "DIRECCIÓN"
	if _font:
		draw_string(_font, pos + Vector2(-42.0, -4.0), title_str, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 11, Color(1.0, 0.88, 0.4))
		draw_string(_font, pos + Vector2(-35.0, 11.0), time_str, HORIZONTAL_ALIGNMENT_CENTER, 70.0, 14, border_col)
	else:
		draw_string(ThemeDB.fallback_font, pos + Vector2(-42.0, -4.0), title_str, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 11, Color(1.0, 0.88, 0.4))
		draw_string(ThemeDB.fallback_font, pos + Vector2(-35.0, 11.0), time_str, HORIZONTAL_ALIGNMENT_CENTER, 70.0, 14, border_col)
