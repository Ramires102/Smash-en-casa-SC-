# ==============================================================================
# StageCollapsingTemple — Templo del Colapso (Cambio de Fase 100% Hardcodeado)
# ==============================================================================
# Ambas fases (PhaseA: Puente del Templo, PhaseB: Islas Fracturadas) están
# pre-construidas en memoria desde el inicio. Cada 20s avisa durante 2.5s y
# colapsa la fase actual mientras emerge la otra, sin instanciar nada nuevo.
# ==============================================================================
class_name StageCollapsingTemple
extends Stage

const PHASE_HOLD_TIME: float = 20.0
const PHASE_WARN_TIME: float = 2.5
const PHASE_TRANS_TIME: float = 0.85

enum CycleState { HOLD, WARN, TRANSITION }

@onready var phase_a_colliders: Node2D = get_node_or_null("StageColliders2D/PhaseAColliders")
@onready var phase_b_colliders: Node2D = get_node_or_null("StageColliders2D/PhaseBColliders")

var _phase_a_3d: Node3D = null
var _phase_b_3d: Node3D = null
var _warn_light: OmniLight3D = null
var _active_phase: int = 0 # 0 = A, 1 = B
var _state: int = CycleState.HOLD
var _timer: float = 0.0

func _ready() -> void:
	super._ready()
	_build_visuals()
	_apply_phase_immediate(0)

func get_spawn_position(player_id: int) -> Vector2:
	# Posiciones seguras sobre tierra firme en AMBAS fases (A y B)
	match player_id:
		1: return Vector2(-200.0, -80.0)
		2: return Vector2(200.0, -80.0)
		3: return Vector2(-135.0, -80.0)
		4: return Vector2(135.0, -80.0)
		_: return Vector2(-180.0, -80.0)

func _process(delta: float) -> void:
	super._process(delta)
	_timer += delta

	match _state:
		CycleState.HOLD:
			if is_instance_valid(_warn_light):
				_warn_light.light_energy = 0.0
			if _timer >= PHASE_HOLD_TIME:
				_timer = 0.0
				_state = CycleState.WARN

		CycleState.WARN:
			var pulse := 0.5 + 0.5 * sin(_timer * 18.0)
			if is_instance_valid(_warn_light):
				_warn_light.light_energy = 1.5 + pulse * 3.5
			var out_node := _phase_a_3d if _active_phase == 0 else _phase_b_3d
			if is_instance_valid(out_node):
				out_node.position.x = sin(_timer * 52.0) * 0.08
				out_node.position.y = cos(_timer * 44.0) * 0.04
			if _timer >= PHASE_WARN_TIME:
				_timer = 0.0
				_state = CycleState.TRANSITION
				var next_phase := 1 - _active_phase
				_set_colliders_active(phase_a_colliders, next_phase == 0)
				_set_colliders_active(phase_b_colliders, next_phase == 1)
				var in_node := _phase_a_3d if next_phase == 0 else _phase_b_3d
				if is_instance_valid(in_node):
					in_node.visible = true
					in_node.position = Vector3(0.0, -10.0, 0.0)

		CycleState.TRANSITION:
			var t := clampf(_timer / PHASE_TRANS_TIME, 0.0, 1.0)
			var ease_in := 1.0 - pow(1.0 - t, 3.0)
			var ease_out := t * t
			var out_node := _phase_a_3d if _active_phase == 0 else _phase_b_3d
			var in_node := _phase_b_3d if _active_phase == 0 else _phase_a_3d
			if is_instance_valid(out_node):
				out_node.position = Vector3(0.0, -12.0 * ease_out, 0.0)
			if is_instance_valid(in_node):
				in_node.position = Vector3(0.0, lerpf(-10.0, 0.0, ease_in), 0.0)
			if is_instance_valid(_warn_light):
				_warn_light.light_energy = lerpf(4.0, 0.0, t)
			if t >= 1.0:
				_active_phase = 1 - _active_phase
				_apply_phase_immediate(_active_phase)
				_timer = 0.0
				_state = CycleState.HOLD

func _apply_phase_immediate(phase: int) -> void:
	_active_phase = phase
	_set_colliders_active(phase_a_colliders, phase == 0)
	_set_colliders_active(phase_b_colliders, phase == 1)
	if is_instance_valid(_phase_a_3d):
		_phase_a_3d.visible = (phase == 0)
		_phase_a_3d.position = Vector3.ZERO
	if is_instance_valid(_phase_b_3d):
		_phase_b_3d.visible = (phase == 1)
		_phase_b_3d.position = Vector3.ZERO

func _set_colliders_active(group: Node2D, active: bool) -> void:
	if group == null:
		return
	for child in group.get_children():
		if child is Area2D:
			child.set_deferred("monitoring", active)
			child.set_deferred("monitorable", active)
		for sub in child.get_children():
			if sub is CollisionShape2D:
				sub.set_deferred("disabled", not active)

func _build_visuals() -> void:
	var vis := Node3D.new()
	vis.name = "Visuals3D"
	add_child(vis)

	var stone_a := StageVisualUpgrader._make_mat(Color(0.24, 0.28, 0.30), 0.1, 0.7)
	var jade_glow := StageVisualUpgrader._make_mat(Color(0.20, 0.92, 0.65), 0.2, 0.25, Color(0.15, 0.88, 0.58), 2.0)
	var stone_b := StageVisualUpgrader._make_mat(Color(0.28, 0.20, 0.24), 0.15, 0.75)
	var amber_glow := StageVisualUpgrader._make_mat(Color(1.0, 0.52, 0.15), 0.2, 0.25, Color(1.0, 0.45, 0.10), 2.2)
	var ruin_bg := StageVisualUpgrader._make_mat(Color(0.14, 0.16, 0.20), 0.1, 0.85)

	# Fondo estático del templo
	StageVisualUpgrader._add_box(vis, Vector3(2.2, 13.0, 2.0), Vector3(-11.0, 3.0, -7.5), ruin_bg)
	StageVisualUpgrader._add_box(vis, Vector3(2.2, 13.0, 2.0), Vector3(11.0, 3.0, -7.5), ruin_bg)
	StageVisualUpgrader._add_torus(vis, 5.2, 5.8, Vector3(0.0, 4.5, -8.5), jade_glow, Vector3(90, 0, 0))

	_warn_light = OmniLight3D.new()
	_warn_light.position = Vector3(0.0, 3.0, 2.0)
	_warn_light.light_color = Color(1.0, 0.22, 0.12)
	_warn_light.light_energy = 0.0
	_warn_light.omni_range = 22.0
	vis.add_child(_warn_light)

	# FASE A: Puente del Templo + Torres Laterales + Dintel Alto (pre-construida)
	_phase_a_3d = Node3D.new()
	_phase_a_3d.name = "PhaseAVisuals"
	vis.add_child(_phase_a_3d)
	StageVisualUpgrader._add_box(_phase_a_3d, Vector3(21.0, 0.85, 4.0), Vector3(0.0, -0.45, 0.0), stone_a)
	StageVisualUpgrader._add_box(_phase_a_3d, Vector3(21.2, 0.10, 4.1), Vector3(0.0, -0.04, 0.0), jade_glow)
	StageVisualUpgrader._add_cyl(_phase_a_3d, 1.4, 2.2, 3.5, Vector3(-5.5, -2.4, 0.0), stone_a, 6)
	StageVisualUpgrader._add_cyl(_phase_a_3d, 1.4, 2.2, 3.5, Vector3(5.5, -2.4, 0.0), stone_a, 6)
	_build_temple_plat(_phase_a_3d, Vector3(-8.0, 3.75, 0.0), 3.6, stone_a, jade_glow)
	_build_temple_plat(_phase_a_3d, Vector3(8.0, 3.75, 0.0), 3.6, stone_a, jade_glow)
	_build_temple_plat(_phase_a_3d, Vector3(0.0, 6.0, 0.0), 4.5, stone_a, jade_glow)

	# FASE B: Islas Fracturadas + Escalones sobre el abismo (pre-construida)
	_phase_b_3d = Node3D.new()
	_phase_b_3d.name = "PhaseBVisuals"
	vis.add_child(_phase_b_3d)
	StageVisualUpgrader._add_box(_phase_b_3d, Vector3(7.0, 0.85, 4.0), Vector3(-7.0, -0.45, 0.0), stone_b)
	StageVisualUpgrader._add_box(_phase_b_3d, Vector3(7.1, 0.10, 4.1), Vector3(-7.0, -0.04, 0.0), amber_glow)
	StageVisualUpgrader._add_cyl(_phase_b_3d, 2.4, 0.9, 2.8, Vector3(-7.0, -2.1, 0.0), stone_b, 6)

	StageVisualUpgrader._add_box(_phase_b_3d, Vector3(7.0, 0.85, 4.0), Vector3(7.0, -0.45, 0.0), stone_b)
	StageVisualUpgrader._add_box(_phase_b_3d, Vector3(7.1, 0.10, 4.1), Vector3(7.0, -0.04, 0.0), amber_glow)
	StageVisualUpgrader._add_cyl(_phase_b_3d, 2.4, 0.9, 2.8, Vector3(7.0, -2.1, 0.0), stone_b, 6)

	_build_temple_plat(_phase_b_3d, Vector3(-3.0, 2.5, 0.0), 3.5, stone_b, amber_glow)
	_build_temple_plat(_phase_b_3d, Vector3(0.0, 4.75, 0.0), 4.0, stone_b, amber_glow)
	_build_temple_plat(_phase_b_3d, Vector3(3.0, 2.5, 0.0), 3.5, stone_b, amber_glow)

func _build_temple_plat(parent: Node3D, pos: Vector3, width: float, body_mat: StandardMaterial3D, trim_mat: StandardMaterial3D) -> void:
	StageVisualUpgrader._add_box(parent, Vector3(width, 0.24, 2.7), pos + Vector3(0, -0.12, 0), body_mat)
	StageVisualUpgrader._add_box(parent, Vector3(width + 0.12, 0.06, 2.8), pos, trim_mat)
