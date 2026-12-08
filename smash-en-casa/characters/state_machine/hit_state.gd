# ==============================================================================
# HitState — Recepción de Daño: Hitlag (Freeze Frames) y Hitstun (Vuelo)
# ==============================================================================
# Se divide en dos etapas consecutivas:
#   1. Hitlag: congela al defensor vibrando en el sitio para dar peso al golpe.
#   2. Hitstun: aplica el vector de Knockback e impide actuar durante N frames,
#      permitiendo una ligera influencia direccional (DI) con el stick.
# ==============================================================================
class_name HitState
extends State

var _pending_knockback: Vector2 = Vector2.ZERO
var _hitlag_remaining: int = 0
var _hitstun_remaining: int = 0
var _knockback_scalar: float = 0.0
var _is_sliding_knockdown: bool = false
var _has_ground_bounced: bool = false
var _last_downward_speed: float = 0.0

func enter(msg: Dictionary = {}) -> void:
	var knockback_vector: Vector2 = msg.get("knockback", Vector2.ZERO)
	var hitstun_frames: int = int(msg.get("hitstun_frames", 20))
	var hitlag_frames: int = int(msg.get("hitlag_frames", 5))

	_pending_knockback = knockback_vector
	_knockback_scalar = float(msg.get("knockback_scalar", knockback_vector.length() / Constants.UNIT_SIZE))
	_hitlag_remaining = hitlag_frames
	_hitstun_remaining = maxi(1, hitstun_frames)
	_is_sliding_knockdown = bool(msg.get("sliding_knockdown", false))
	_has_ground_bounced = false
	_last_downward_speed = maxf(0.0, knockback_vector.y)

	if character:
		character.velocity = _pending_knockback if _hitlag_remaining <= 0 else Vector2.ZERO
		if character.anim_controller:
			character.anim_controller.is_sliding_knockdown = _is_sliding_knockdown
			character.anim_controller.play_animation("Hit", 1.0, 0.02)

	var shake_amt: float = clampf(_knockback_scalar * 0.25, 2.0, 10.0)
	Events.camera_shake_requested.emit(shake_amt)

func exit() -> void:
	_hitlag_remaining = 0
	_hitstun_remaining = 0
	_is_sliding_knockdown = false
	_has_ground_bounced = false
	_last_downward_speed = 0.0
	if character and character.anim_controller:
		character.anim_controller.is_sliding_knockdown = false
	_restore_visual_offset()

func physics_update(delta: float) -> void:
	if character == null:
		return

	# Registrar la velocidad de caída antes de cualquier choque
	if character.velocity.y > 0.0:
		_last_downward_speed = character.velocity.y
	elif _pending_knockback.y > 0.0:
		_last_downward_speed = _pending_knockback.y

	# Fase 1: Hitlag (congelamiento + vibración visual)
	if _hitlag_remaining > 0:
		_hitlag_remaining -= 1
		character.velocity = Vector2.ZERO
		_apply_hitlag_shake()
		if _hitlag_remaining == 0:
			_restore_visual_offset()
			character.velocity = _pending_knockback
		return

	# Prevención de atravesar el escenario y ejecución de Rebote contra el suelo
	if not _has_ground_bounced and _last_downward_speed > 60.0:
		_check_ground_bounce_collision(delta)

	# Fase 2: Hitstun (vuelo por knockback o deslizamiento contra la lona)
	if _is_sliding_knockdown and character.is_on_floor():
		character.velocity.x = CharacterController.damp(character.velocity.x, 0.0, 7.5, delta)
		character.velocity.y = 0.0
	else:
		var move_x: float = character.get_input_vector().x
		if absf(move_x) > 0.1:
			character.velocity.x += move_x * (3.5 * Constants.UNIT_SIZE) * delta
		character.velocity.x = CharacterController.damp(character.velocity.x, 0.0, 1.8, delta)

	_hitstun_remaining -= 1
	if _hitstun_remaining <= 0:
		_is_sliding_knockdown = false
		if character.anim_controller:
			character.anim_controller.is_sliding_knockdown = false
		state_machine.transition_to("Idle" if character.is_on_floor() else "Fall")

func _check_ground_bounce_collision(delta: float) -> void:
	if not character or not character.is_inside_tree():
		return

	var is_touching_floor: bool = character.is_on_floor()

	# Detección por raycast hacia abajo para anticipar suelos o plataformas one-way y evitar atravesar
	var world_2d = character.get_world_2d()
	if world_2d:
		var space_state = world_2d.direct_space_state
		var check_dist: float = maxf(28.0, _last_downward_speed * delta + 18.0)
		var ray_query := PhysicsRayQueryParameters2D.create(
			character.global_position,
			character.global_position + Vector2(0.0, check_dist),
			1
		)
		var ray_hit: Dictionary = space_state.intersect_ray(ray_query)
		if not ray_hit.is_empty():
			var hit_y: float = float(ray_hit["position"].y)
			if (character.global_position.y + 20.0) >= (hit_y - 8.0):
				character.global_position.y = hit_y - 20.0
				is_touching_floor = true

	if is_touching_floor and not _has_ground_bounced:
		_execute_ground_bounce()

func _execute_ground_bounce() -> void:
	_has_ground_bounced = true
	var victim_percent: float = 0.0
	if character:
		if "damage_percentage" in character:
			victim_percent = character.damage_percentage
		elif character.stats and "damage_percentage" in character.stats:
			victim_percent = character.stats.damage_percentage
	var impact_speed: float = maxf(_last_downward_speed, abs(_pending_knockback.y))

	# Mayor porcentaje de daño y mayor fuerza = mayor rebote; menor porcentaje = menor rebote
	var base_bounce: float = 8.5 * Constants.UNIT_SIZE
	var percent_bounce: float = (victim_percent / 100.0) * (14.0 * Constants.UNIT_SIZE)
	var force_ratio: float = clampf(impact_speed / (20.0 * Constants.UNIT_SIZE), 0.5, 2.0)
	var force_bounce: float = force_ratio * (3.5 * Constants.UNIT_SIZE)
	var total_rebound_vy: float = -(base_bounce + percent_bounce + force_bounce)
	total_rebound_vy = clampf(total_rebound_vy, -26.0 * Constants.UNIT_SIZE, -8.0 * Constants.UNIT_SIZE)

	character.velocity.x *= 0.60
	character.velocity.y = total_rebound_vy
	_pending_knockback = character.velocity

	var bounce_stun: int = int(round(abs(total_rebound_vy) / (Constants.UNIT_SIZE * 0.40)))
	_hitstun_remaining = maxi(_hitstun_remaining, maxi(24, bounce_stun))
	_hitlag_remaining = 4

	var shake: float = clampf(abs(total_rebound_vy) / (Constants.UNIT_SIZE * 1.6), 5.0, 16.0)
	Events.camera_shake_requested.emit(shake)

	var sfx: AudioStreamWAV = UIThemeUtils.synth_sweep(240.0, 70.0, 0.16, 0.65)
	if sfx:
		AudioManager.play_sfx(sfx, randf_range(0.92, 1.08))

func _apply_hitlag_shake() -> void:
	if character and character.visual_controller:
		var amp: float = clampf(_knockback_scalar * 0.002, 0.025, 0.075)
		var sign_dir: float = 1.0 if (_hitlag_remaining % 2 == 0) else -1.0
		character.visual_controller.hitlag_shake_offset = Vector3(sign_dir * amp, randf_range(-amp * 0.5, amp * 0.5), 0.0)

func _restore_visual_offset() -> void:
	if character and character.visual_controller:
		character.visual_controller.hitlag_shake_offset = Vector3.ZERO
