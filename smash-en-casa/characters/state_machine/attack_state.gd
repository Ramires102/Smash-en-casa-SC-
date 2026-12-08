# ==============================================================================
# AttackState — Ejecutor de Ataques Basado en Frame Data (60 FPS)
# ==============================================================================
# Ciclo de vida universal de todo movimiento de pelea dividido en 3 fases:
#   1. Startup (Anticipación): el personaje prepara el golpe; Hitbox APAGADA.
#   2. Active (Impacto): la Hitbox se ENCIENDE y puede dañar al rival.
#   3. Recovery (Recuperación): la Hitbox se APAGA; vulnerable si falló, o
#      cancelable hacia el siguiente eslabón del combo (`combo_next`).
# Soporta además proyectiles, Time Stop, Divekicks y agarres cinemáticos.
# ==============================================================================
class_name AttackState
extends State

const DEFAULT_PROJECTILE_SCENE: PackedScene = preload("res://combat/projectile.tscn")
const HORNET_AIR_SPIKE_BARRAGE: AttackData = preload("res://characters/hornet/attacks/hornet_special_side_air.tres")
const HORNET_SINGLE_SPIKE_BALL: AttackData = preload("res://characters/hornet/attacks/hornet_special_neutral.tres")

var current_attack_data: AttackData
var frame_cursor: int = 0
var startup_end_frame: int = 0
var active_end_frame: int = 0
var total_end_frame: int = 0
var hitbox_is_active: bool = false

var _combo_buffered: bool = false
var _started_in_air: bool = false
var _second_hit_triggered: bool = false
var _impulse_applied: bool = false
var _is_vaulting_behind: bool = false
var _pogo_bounced: bool = false
var _landing_lag_triggered: bool = false
var has_hit_target: bool = false
var hit_defender: Node2D = null

var _charge_max_notified: bool = false
var _freddy_throw_active: bool = false
var _freddy_throw_timer: float = 0.0
var _freddy_throw_prompt: Node2D = null
var _freddy_grabbed_defender: Node2D = null
var _freddy_throw_input_grace: float = 0.0  # Cooldown para no leer input residual

#region Entrada y Preparación del Movimiento
func enter(msg: Dictionary = {}) -> void:
	if msg.has("attack_data") and msg["attack_data"] != null:
		current_attack_data = msg["attack_data"]
	else:
		current_attack_data = character.get_current_attack() if character else null

	if current_attack_data == null or character == null:
		if character:
			state_machine.transition_to("Idle" if character.is_on_floor() else "Fall")
		return

	# Adelante + Especial en el aire de Hornet:
	# - Con 5/5 de Seda: gasta la Seda y dispara 5 Bolas de Pinchos repartidas en abanico.
	# - Con menos de 5 de Seda: no gasta Seda y dispara 1 Bola de Pinchos.
	if character.is_hornet() and not character.is_on_floor() and current_attack_data.id == "hornet_special_side":
		if character.can_afford_silk(HORNET_AIR_SPIKE_BARRAGE):
			current_attack_data = HORNET_AIR_SPIKE_BARRAGE
		else:
			current_attack_data = HORNET_SINGLE_SPIKE_BALL

	# Verificación y cobro limpio de Seda (exclusivo de Hornet).
	# Si no alcanza la Seda, usa una variante ligera de Aguja (0 Seda) para nunca ignorar el botón.
	if character.is_hornet() and current_attack_data.silk_cost > 0:
		if character.can_afford_silk(current_attack_data):
			character.consume_silk(current_attack_data.silk_cost)
		else:
			current_attack_data = _make_hornet_no_silk_fallback(current_attack_data)

	frame_cursor = 1
	hitbox_is_active = false
	_combo_buffered = false
	_second_hit_triggered = false
	_impulse_applied = false
	_is_vaulting_behind = false
	_pogo_bounced = false
	_landing_lag_triggered = false
	has_hit_target = false
	hit_defender = msg["hit_defender"] as Node2D if (msg.has("hit_defender") and is_instance_valid(msg["hit_defender"])) else null
	_started_in_air = not character.is_on_floor()
	_charge_max_notified = false
	_freddy_throw_active = false
	_freddy_throw_timer = 0.0
	_freddy_throw_prompt = null
	_freddy_grabbed_defender = null
	_freddy_throw_input_grace = 0.0

	if character.hitbox and not character.hitbox.hit_confirmed.is_connected(_on_hitbox_hit_confirmed):
		character.hitbox.hit_confirmed.connect(_on_hitbox_hit_confirmed)

	var anim_name: String = current_attack_data.animation_name if not current_attack_data.animation_name.is_empty() else "Attack"
	var anim_lower: String = anim_name.to_lower()
	if anim_lower == "specialup" or anim_lower == "special_up" or current_attack_data.id == "hornet_special_up":
		character.can_up_special = false
	elif current_attack_data.is_time_stop:
		character.consume_special_down_charge()
	elif character.is_freddy():
		if current_attack_data.id == "freddy_special_neutral":
			character.consume_special_down_charge(25.0)
		elif current_attack_data.id == "freddy_special_side":
			character.consume_special_down_charge(15.0)

	_apply_entry_positioning_modifiers(anim_name)

	startup_end_frame = maxi(1, current_attack_data.startup_frames)
	active_end_frame = startup_end_frame + maxi(1, current_attack_data.active_frames)
	total_end_frame = active_end_frame + maxi(0, current_attack_data.recovery_frames)

	if character.is_sans() and current_attack_data.id == "sans_jab2":
		var target_opp: Node2D = hit_defender if is_instance_valid(hit_defender) else _find_opponent()
		if is_instance_valid(target_opp):
			var facing: float = character.get_facing_direction()
			var fwd_m: float = clampf(((target_opp.global_position.x - character.global_position.x) * facing) / Constants.UNIT_SIZE, 0.75, 2.2)
			var rel_y_m: float = clampf((character.global_position.y - target_opp.global_position.y) / Constants.UNIT_SIZE, -0.4, 4.5)
			var floor_to_target_m: float = maxf(1.5, (-target_opp.global_position.y / Constants.UNIT_SIZE) + 0.85)
			var floor_local_y_m: float = character.global_position.y / Constants.UNIT_SIZE
			var runtime_atk := current_attack_data.duplicate() as AttackData
			runtime_atk.hitbox_offset = Vector3(fwd_m, rel_y_m, 0.0)
			current_attack_data = runtime_atk
			if character.anim_controller and character.anim_controller.has_method("set_sans_jab2_target"):
				character.anim_controller.set_sans_jab2_target(floor_to_target_m, fwd_m, floor_local_y_m)

	character.execute_attack(current_attack_data)

	if character.anim_controller:
		var total_duration_sec: float = float(maxi(1, total_end_frame)) / 60.0
		character.anim_controller.play_attack_animation(anim_name, total_duration_sec, current_attack_data)

	_sync_frame_phase()

## Genera una versión ligera sin costo de Seda si Hornet usa un Arte de Seda estando en 0 carretes.
func _make_hornet_no_silk_fallback(base_atk: AttackData) -> AttackData:
	var fb: AttackData = base_atk.duplicate() as AttackData
	fb.silk_cost = 0
	fb.second_hit_frame = 0
	fb.disable_gravity_during_active = false
	if base_atk.id == "hornet_special_side":
		fb.id = "hornet_special_side_nosilk"
		fb.attack_name = "Estocada de Aguja (Sin Seda)"
		fb.damage = 8.5
		fb.base_knockback = 8.5
		fb.knockback_scaling = 50.0
		fb.hitbox_offset = Vector3(1.25, 0.18, 0.0)
		fb.hitbox_radius = 0.80
		fb.self_impulse = Vector2(6.2, 0.0)
		fb.vfx_type = "silk_needle_lunge"
	elif base_atk.id == "hornet_special_down":
		fb.id = "hornet_special_down_nosilk"
		fb.attack_name = "Remolino de Aguja (Sin Seda)"
		fb.damage = 8.0
		fb.base_knockback = 9.0
		fb.knockback_scaling = 52.0
		fb.active_frames = 8
		fb.recovery_frames = 14
		fb.hitbox_radius = 1.12
		fb.vfx_type = "silk_nair_surround"
	else:
		fb.damage = maxf(4.0, base_atk.damage * 0.65)
	return fb

func _apply_entry_positioning_modifiers(anim_name: String) -> void:
	# 1. Giro de 180° al iniciar (ej. Gogeta Down Special 2)
	if current_attack_data.flip_facing_on_start:
		var new_dir: float = -character.get_facing_direction()
		character.set_facing_direction(new_dir, true)
		if is_instance_valid(hit_defender):
			hit_defender.global_position.x = character.global_position.x + new_dir * 0.96 * Constants.UNIT_SIZE
			hit_defender.global_position.y = minf(hit_defender.global_position.y, character.global_position.y - 0.44 * Constants.UNIT_SIZE)
			hit_defender.velocity = Vector2(0.0, -1.8 * Constants.UNIT_SIZE)
			if hit_defender.has_method("set_facing_direction"):
				hit_defender.set_facing_direction(-new_dir)
	else:
		var enter_input: Vector2 = character.get_input_vector()
		var is_special: bool = current_attack_data.is_special_attack or anim_name.to_lower().begins_with("special")
		if absf(enter_input.x) > 0.25 and (not current_attack_data.is_aerial or is_special):
			character.update_facing_direction(enter_input.x)

	# 2. Remate aéreo: alinear al rival frente al puño (Gogeta Up Special 2)
	if current_attack_data.pose_style == "up_special_followup_punch":
		var target_opp: Node2D = hit_defender if is_instance_valid(hit_defender) else _find_opponent()
		if is_instance_valid(target_opp):
			var facing: float = character.get_facing_direction()
			target_opp.global_position = Vector2(
				character.global_position.x + facing * 0.88 * Constants.UNIT_SIZE,
				character.global_position.y - 0.06 * Constants.UNIT_SIZE
			)
			target_opp.velocity = Vector2(0.0, -2.2 * Constants.UNIT_SIZE)
		character.velocity = Vector2(character.get_facing_direction() * 1.8 * Constants.UNIT_SIZE, -2.6 * Constants.UNIT_SIZE)

	# 3. Teletransporte frente al rival (Gogeta Side Special 3)
	if current_attack_data.snap_in_front_of_opponent:
		var opp: Node2D = _find_opponent()
		if is_instance_valid(opp):
			var dx: float = opp.global_position.x - character.global_position.x
			var dir_to_opp: float = (1.0 if dx >= 0.0 else -1.0) if absf(dx) > 2.0 else character.get_facing_direction()
			character.set_facing_direction(dir_to_opp)
			character.global_position.x = opp.global_position.x - dir_to_opp * 1.12 * Constants.UNIT_SIZE
			character.global_position.y = minf(character.global_position.y, opp.global_position.y - 0.42 * Constants.UNIT_SIZE)
			character.velocity = Vector2(0.0, -1.5 * Constants.UNIT_SIZE)
			_started_in_air = true

	# 4. Salto o suspensión inicial para patadas en picada (Divekick)
	if current_attack_data.is_divekick:
		character.is_fast_falling = false
		if character.is_on_floor():
			character.global_position.y -= 2.0
			character.velocity = Vector2(character.get_facing_direction() * 1.5 * Constants.UNIT_SIZE, -8.5 * Constants.UNIT_SIZE)
			_started_in_air = true
		else:
			character.velocity.x *= 0.25
			character.velocity.y = minf(0.0, character.velocity.y * 0.15)
#endregion

#region Avance por Frame, Físicas de Ataque y Cadenas de Combo
func physics_update(delta: float) -> void:
	if character == null or current_attack_data == null:
		return

	if _freddy_throw_active:
		_process_freddy_throw_choice(delta)
		return

	if current_attack_data.combo_next != null:
		if character.is_normal_attack_pressed() or character.is_special_attack_pressed():
			_combo_buffered = true

	_process_defender_capture_mechanics()

	if character.is_self_hitlag_active():
		return

	if _update_attack_movement(delta):
		return

	frame_cursor += 1
	_sync_frame_phase()

	if character.is_freddy() and current_attack_data.id == "freddy_special_down":
		if frame_cursor >= startup_end_frame and frame_cursor <= active_end_frame:
			var is_holding: bool = character.is_special_held()
			var not_full: bool = character.special_down_charge < Character.SPECIAL_DOWN_MAX_CHARGE
			if is_holding and not_full:
				# Carga continua de Ki según cuánto mantenga presionado Especial
				character.add_special_down_charge(1.2)
				frame_cursor = startup_end_frame + 2
				_sync_frame_phase()
				if character.is_shield_pressed() or character.is_shield_just_pressed():
					state_machine.transition_to("Shield")
					return
				if character.is_jump_just_pressed():
					state_machine.transition_to("Jump")
					return
			else:
				if not not_full and not _charge_max_notified:
					_charge_max_notified = true
					Events.camera_shake_requested.emit(3.5)
		else:
			character.add_special_down_charge(0.75)

	# Encadenamiento automático al conectar (ej. Up-B Remate / Down-B Patada)
	if current_attack_data.auto_followup_on_hit != null:
		if (has_hit_target or current_attack_data.auto_followup_always) and frame_cursor > active_end_frame:
			state_machine.transition_to("Attack", {
				"attack_data": current_attack_data.auto_followup_on_hit,
				"hit_defender": hit_defender
			})
			return

	# Cancelación del recovery hacia el siguiente golpe del combo (Jab 1->2->3 o Rekka 1->2->3)
	var can_chain_combo: bool = (not current_attack_data.combo_requires_hit) or has_hit_target
	if _combo_buffered and can_chain_combo and current_attack_data.combo_next != null and frame_cursor > active_end_frame:
		state_machine.transition_to("Attack", {
			"attack_data": current_attack_data.combo_next,
			"hit_defender": hit_defender
		})
		return

	# Cancelación temprana (FAF / IASA) para movimientos fluidos durante la recuperación
	if current_attack_data.faf_frame > 0 and frame_cursor >= current_attack_data.faf_frame and frame_cursor > active_end_frame:
		if _try_faf_cancel():
			return

	if frame_cursor > total_end_frame:
		_exit_to_next_state()

func _try_faf_cancel() -> bool:
	if character == null:
		return false
	if character.is_attack_just_pressed():
		state_machine.transition_to("Attack")
		return true
	if character.is_jump_just_pressed():
		if character.is_on_floor():
			state_machine.transition_to("Jump")
			return true
		elif character.air_jumps_left > 0:
			state_machine.transition_to("Jump", {"is_air_jump": true})
			return true
	if character.is_shield_pressed() and character.is_on_floor():
		state_machine.transition_to("Shield")
		return true
	var in_vec: Vector2 = character.get_input_vector()
	if character.is_on_floor() and absf(in_vec.x) > 0.25:
		state_machine.transition_to("Run")
		return true
	return false

## Actualiza el movimiento del atacante; devuelve `true` si aterrizó con cancelación de ataque en este frame.
func _update_attack_movement(delta: float) -> bool:
	var input_vec: Vector2 = character.get_input_vector()

	if current_attack_data.is_divekick and not _pogo_bounced:
		var facing: float = character.get_facing_direction()
		if frame_cursor <= startup_end_frame:
			character.velocity.x = CharacterController.damp(character.velocity.x, 0.0, 7.5, delta)
			character.velocity.y = -character.get_gravity_value() * delta
		elif frame_cursor <= active_end_frame:
			if character.is_on_floor() and frame_cursor > startup_end_frame + 1:
				if hitbox_is_active:
					hitbox_is_active = false
					character.deactivate_hitbox()
				Events.camera_shake_requested.emit(6.0)
				character.velocity = Vector2(facing * 4.5 * Constants.UNIT_SIZE, 0.0)
				frame_cursor = active_end_frame + 1
				var land_rec: int = current_attack_data.landing_lag_frames if current_attack_data.landing_lag_frames > 0 else 9
				total_end_frame = active_end_frame + land_rec
				_sync_frame_phase()
				return true
			var dk_vx: float = current_attack_data.divekick_speed.x if current_attack_data.divekick_speed.x > 0.0 else (13.5 * Constants.UNIT_SIZE)
			var dk_vy: float = current_attack_data.divekick_speed.y if current_attack_data.divekick_speed.y > 0.0 else (20.0 * Constants.UNIT_SIZE)
			character.velocity = Vector2(facing * dk_vx, dk_vy)
		elif character.is_on_floor():
			character.velocity.x = CharacterController.damp(character.velocity.x, 0.0, CharacterController.TS_GROUND_FRICTION * 1.6, delta)
	elif _started_in_air and current_attack_data.is_aerial and not _landing_lag_triggered and character.is_on_floor() and frame_cursor > 2:
		# Aterrizaje durante un ataque aéreo: Auto-Cancel o Landing Lag limpio
		_landing_lag_triggered = true
		if hitbox_is_active:
			hitbox_is_active = false
			character.deactivate_hitbox()
		var is_autocancel: bool = (
			(current_attack_data.autocancel_before > 0 and frame_cursor <= current_attack_data.autocancel_before)
			or (current_attack_data.autocancel_after > 0 and frame_cursor >= current_attack_data.autocancel_after)
		)
		var lag_frames: int = Constants.NORMAL_LANDING_LAG_FRAMES if is_autocancel else (
			current_attack_data.landing_lag_frames if current_attack_data.landing_lag_frames > 0 else 0
		)
		if lag_frames > 0:
			character.velocity.x *= 0.45
			frame_cursor = active_end_frame + 1
			total_end_frame = active_end_frame + lag_frames
			_sync_frame_phase()
			return true
	elif character.is_on_floor() and not _is_vaulting_behind:
		character.velocity.x = CharacterController.damp(character.velocity.x, 0.0, CharacterController.TS_GROUND_FRICTION * 0.85, delta)
	elif not _is_vaulting_behind and absf(input_vec.x) > 0.1 and character.controller:
		character.velocity.x = CharacterController.damp(
			character.velocity.x,
			input_vec.x * character.controller.get_air_speed() * 0.75,
			5.0,
			delta
		)
	return false
#endregion

#region Sincronización de Fases (Startup / Active / Recovery)
func _sync_frame_phase() -> void:
	if current_attack_data == null or character == null:
		return

	# Impulso propio (tolera Vector2 o Vector3 serializado en recursos .tres)
	var raw_imp: Variant = current_attack_data.self_impulse
	var imp: Vector2 = Vector2.ZERO
	if raw_imp is Vector2:
		imp = raw_imp
	elif raw_imp is Vector3:
		imp = Vector2(raw_imp.x, raw_imp.y)

	var imp_frame: int = maxi(1, current_attack_data.self_impulse_frame) if current_attack_data.self_impulse_frame > 0 else startup_end_frame
	if not _impulse_applied and frame_cursor >= imp_frame:
		if character.is_sans() and current_attack_data.id == "sans_special_up":
			_impulse_applied = true
			var move_vec: Vector2 = character.current_input.movement if character.current_input else Vector2.ZERO
			var tp_dir := Vector2(move_vec.x * 0.65, -1.0 if move_vec.y >= -0.2 else 0.35).normalized()
			if character.is_on_floor() and tp_dir.y < 0.0:
				character.global_position.y -= 2.0
			character.move_and_collide(tp_dir * 220.0)
			character.velocity = Vector2(tp_dir.x * 110.0, -150.0)
			Events.camera_shake_requested.emit(3.5)
			if ResourceLoader.exists("res://assets/audio/sfx/undertale_teleport.wav"):
				AudioManager.play_sfx(load("res://assets/audio/sfx/undertale_teleport.wav") as AudioStream, 1.0)
		elif imp.x != 0.0 or imp.y != 0.0:
			_impulse_applied = true
			var facing: float = character.get_facing_direction()
			character.velocity.x = imp.x * facing * Constants.UNIT_SIZE
			if imp.y != 0.0:
				if imp.y > 0.0 and character.is_on_floor():
					character.global_position.y -= 2.0
				character.velocity.y = -imp.y * Constants.UNIT_SIZE
			if character.is_megaman() and current_attack_data.id == "megaman_special_up":
				var rush_scene: PackedScene = load("res://characters/megaman/rush_coil_entity.tscn") as PackedScene
				if rush_scene and character.get_parent():
					var rush_inst: Node = rush_scene.instantiate()
					character.get_parent().add_child(rush_inst)
					if rush_inst is Node2D:
						rush_inst.global_position = character.global_position + Vector2(0.0, 14.0)

	# Reactivación limpia de Hitbox para ataques de doble impacto (ej. Jab 1 / Up-B)
	if not _second_hit_triggered and current_attack_data.second_hit_frame > 0 and frame_cursor >= current_attack_data.second_hit_frame:
		_second_hit_triggered = true
		if character.hitbox:
			character.hitbox.reset_hit_registry()

	# Invocación de proyectiles y activación de Time Stop
	if current_attack_data.spawns_projectile:
		var target_proj_frame: int = current_attack_data.projectile_spawn_frame if current_attack_data.projectile_spawn_frame > 0 else startup_end_frame
		if frame_cursor == target_proj_frame:
			_spawn_projectiles()

	if current_attack_data.is_time_stop:
		var target_stop_frame: int = current_attack_data.time_stop_frame if current_attack_data.time_stop_frame > 0 else startup_end_frame
		if frame_cursor == target_stop_frame:
			Events.trigger_time_stop(current_attack_data.time_stop_duration_sec, character)
			Events.camera_shake_requested.emit(8.0)
			if character.is_sans() and ResourceLoader.exists("res://assets/audio/sfx/undertale_slam.wav"):
				AudioManager.play_sfx(load("res://assets/audio/sfx/undertale_slam.wav") as AudioStream, 1.0)

	if character.is_sans() and current_attack_data.id == "sans_bair" and frame_cursor == startup_end_frame + 1:
		AudioManager.play_sfx(UIThemeUtils.synth_sweep(235.0, 125.0, 0.28, 0.38), 1.0)

	var phase: String = "startup"
	if frame_cursor <= startup_end_frame:
		phase = "startup"
		if hitbox_is_active:
			hitbox_is_active = false
			character.deactivate_hitbox()
	elif frame_cursor <= active_end_frame:
		phase = "active"
		if not hitbox_is_active:
			hitbox_is_active = true
			character.activate_hitbox(current_attack_data)
	else:
		phase = "recovery"
		if hitbox_is_active:
			hitbox_is_active = false
			character.deactivate_hitbox()

	if character.anim_controller:
		character.anim_controller.update_attack_frame(frame_cursor, phase, current_attack_data)
#endregion

#region Mecánicas Cinemáticas al Conectar Impacto
func _on_hitbox_hit_confirmed(impact: ImpactData) -> void:
	has_hit_target = true

	if impact == null or not is_instance_valid(impact.target) or not (impact.target is Node2D):
		return

	hit_defender = impact.target as Node2D
	var facing: float = character.get_facing_direction()
	character.unlock_combo_on_hit(current_attack_data)

	if current_attack_data.pull_defender_to_attacker:
		character._self_hitlag_remaining = mini(character._self_hitlag_remaining, 2)
		_set_defender_hitlag_and_hitstun(2, 20)
		var pull_target := Vector2(character.global_position.x + facing * 1.15 * Constants.UNIT_SIZE, character.global_position.y - 0.20 * Constants.UNIT_SIZE)
		var pull_vel: Vector2 = (pull_target - hit_defender.global_position).limit_length(14.0 * Constants.UNIT_SIZE) * 3.5
		_override_defender_pending_kb(Vector2(pull_vel.x, -3.0 * Constants.UNIT_SIZE))

	# Teletransporte Estático de Freddy SSJ3 (Up-Special): agarre táctico y menú de 4 direcciones
	if character.is_freddy() and current_attack_data.id == "freddy_special_up":
		_start_freddy_throw_choice(impact)
		return

	# Veneno KARMA (KR) de Sans al conectar especiales o Estaca del Karma (Dair)
	if character.is_sans() and (current_attack_data.is_special_attack or current_attack_data.id == "sans_dair"):
		if impact.target.has_method("apply_karma"):
			impact.target.apply_karma(1.6, 2.5)

	# Rebote Pogo característico de Hornet (Hollow Knight / Silksong) al conectar Picada "¡Shaw!"
	if current_attack_data.id == "hornet_dair" and not _pogo_bounced:
		_pogo_bounced = true
		character.velocity = Vector2(-facing * 2.4 * Constants.UNIT_SIZE, -10.8 * Constants.UNIT_SIZE)
		character.can_air_dodge = true
		character.can_up_special = true
		if hitbox_is_active:
			hitbox_is_active = false
			character.deactivate_hitbox()
		frame_cursor = active_end_frame + 1
		total_end_frame = active_end_frame + 7
		Events.camera_shake_requested.emit(5.0)

	# Primer impacto de Jab doble de Hornet: micro-flinch para enlazar limpiamente el 2° golpe de Aguja
	if current_attack_data.id == "hornet_jab" and current_attack_data.second_hit_frame > 0 and not _second_hit_triggered:
		_set_defender_hitlag_and_hitstun(2, 14)
		_override_defender_pending_kb(Vector2(facing * 1.4 * Constants.UNIT_SIZE, -0.6 * Constants.UNIT_SIZE))

	# Primer impacto de Tormenta de Seda (Down-B): retiene al rival en el vórtice para el remate final
	if current_attack_data.id == "hornet_special_down" and current_attack_data.second_hit_frame > 0 and not _second_hit_triggered:
		var pull_x: float = clampf((character.global_position.x - hit_defender.global_position.x) * 3.5, -4.0 * Constants.UNIT_SIZE, 4.0 * Constants.UNIT_SIZE)
		_set_defender_hitlag_and_hitstun(4, 18)
		_override_defender_pending_kb(Vector2(pull_x, -2.0 * Constants.UNIT_SIZE))

	if current_attack_data.vault_behind_on_hit:
		_is_vaulting_behind = true
		character.global_position.y -= 2.0
		character.velocity = Vector2(facing * 9.2 * Constants.UNIT_SIZE, -7.8 * Constants.UNIT_SIZE)
		_override_defender_pending_kb(Vector2(facing * 1.5 * Constants.UNIT_SIZE, -6.4 * Constants.UNIT_SIZE))

	if current_attack_data.drag_defender_on_hit:
		character._self_hitlag_remaining = mini(character._self_hitlag_remaining, 2)
		_set_defender_hitlag_and_hitstun(2, maxi(26, (active_end_frame - frame_cursor) + 18))
		_override_defender_pending_kb(Vector2(character.velocity.x, minf(character.velocity.y, -8.5 * Constants.UNIT_SIZE)))

	if current_attack_data.toss_behind_on_hit:
		hit_defender.global_position.x = character.global_position.x + facing * 0.78 * Constants.UNIT_SIZE
		hit_defender.global_position.y = minf(hit_defender.global_position.y, character.global_position.y - 0.24 * Constants.UNIT_SIZE)
		character._self_hitlag_remaining = 9
		_set_defender_hitlag_and_hitstun(9, 46)
		_override_defender_pending_kb(Vector2(-facing * 2.2 * Constants.UNIT_SIZE, -6.8 * Constants.UNIT_SIZE))

	if current_attack_data.sliding_knockdown:
		character._self_hitlag_remaining = 8
		_set_defender_hitlag_and_hitstun(8, 38)
		_override_defender_pending_kb(Vector2(facing * 13.2 * Constants.UNIT_SIZE, -0.3 * Constants.UNIT_SIZE))
		if "state_machine" in hit_defender and hit_defender.state_machine and hit_defender.state_machine.current_state:
			var st: Node = hit_defender.state_machine.current_state
			if "_is_sliding_knockdown" in st:
				st._is_sliding_knockdown = true

func _process_defender_capture_mechanics() -> void:
	if current_attack_data == null or not is_instance_valid(hit_defender):
		return
	var facing: float = character.get_facing_direction()

	if current_attack_data.pull_defender_to_attacker and frame_cursor <= total_end_frame:
		var pull_target := Vector2(
			character.global_position.x + facing * 1.10 * Constants.UNIT_SIZE,
			character.global_position.y - 0.15 * Constants.UNIT_SIZE
		)
		hit_defender.global_position = hit_defender.global_position.lerp(pull_target, 0.35)
		hit_defender.velocity = Vector2.ZERO
		_override_defender_pending_kb(Vector2(0.0, -2.5 * Constants.UNIT_SIZE))

	if current_attack_data.drag_defender_on_hit and frame_cursor <= active_end_frame:
		var target_pos := Vector2(
			character.global_position.x + facing * 0.78 * Constants.UNIT_SIZE,
			character.global_position.y - 0.10 * Constants.UNIT_SIZE
		)
		hit_defender.global_position = hit_defender.global_position.lerp(target_pos, 0.5)
		hit_defender.velocity = character.velocity
		_override_defender_pending_kb(character.velocity)

	if current_attack_data.toss_behind_on_hit and frame_cursor <= active_end_frame:
		var active_len: int = maxi(1, active_end_frame - startup_end_frame)
		var active_progress: float = clampf(float(frame_cursor - startup_end_frame) / float(active_len), 0.0, 1.0)
		var arc_t: float = smoothstep(0.32, 1.0, active_progress)
		var local_offset_x: float = lerpf(0.78, -0.98, arc_t) * facing * Constants.UNIT_SIZE
		var arc_height: float = (0.26 + sin(arc_t * PI) * 0.62 + arc_t * 0.20) * Constants.UNIT_SIZE
		var target_vec := Vector2(character.global_position.x + local_offset_x, character.global_position.y - arc_height)
		var launch_vel := Vector2(-facing * 1.2 * Constants.UNIT_SIZE, -2.0 * Constants.UNIT_SIZE)
		hit_defender.global_position = hit_defender.global_position.lerp(target_vec, 0.55)
		hit_defender.velocity = launch_vel
		_override_defender_pending_kb(launch_vel)

	if current_attack_data.flip_facing_on_start and frame_cursor <= startup_end_frame:
		var target_vec := Vector2(
			character.global_position.x + facing * 0.96 * Constants.UNIT_SIZE,
			character.global_position.y - 0.44 * Constants.UNIT_SIZE
		)
		var hold_vel := Vector2(0.0, -1.4 * Constants.UNIT_SIZE)
		hit_defender.global_position = hit_defender.global_position.lerp(target_vec, 0.45)
		hit_defender.velocity = hold_vel
		_override_defender_pending_kb(hold_vel)

func _set_defender_hitlag_and_hitstun(hitlag_f: int, hitstun_f: int) -> void:
	if is_instance_valid(hit_defender) and "state_machine" in hit_defender and hit_defender.state_machine and hit_defender.state_machine.current_state:
		var st: Node = hit_defender.state_machine.current_state
		if "_hitlag_remaining" in st:
			st._hitlag_remaining = hitlag_f
		if "_hitstun_remaining" in st:
			st._hitstun_remaining = maxi(st._hitstun_remaining, hitstun_f)

func _override_defender_pending_kb(new_kb: Vector2) -> void:
	if is_instance_valid(hit_defender) and "state_machine" in hit_defender and hit_defender.state_machine and hit_defender.state_machine.current_state:
		var st: Node = hit_defender.state_machine.current_state
		if "_pending_knockback" in st:
			st._pending_knockback = new_kb

func _find_opponent() -> Node2D:
	if character == null or character.get_parent() == null:
		return null
	for child in character.get_parent().get_children():
		if child != character and child is CharacterBody2D:
			return child as Node2D
	return null
#endregion

#region Invocación de Proyectiles y Limpieza de Salida
func _spawn_projectiles() -> void:
	if not character or not current_attack_data:
		return
	var proj_scene: PackedScene = current_attack_data.projectile_scene if current_attack_data.projectile_scene != null else DEFAULT_PROJECTILE_SCENE
	var facing: float = character.get_facing_direction()
	var spawn_pos: Vector2 = character.global_position + Vector2(
		current_attack_data.projectile_offset.x * Constants.UNIT_SIZE * facing,
		-current_attack_data.projectile_offset.y * Constants.UNIT_SIZE
	)
	var spread: Array[float] = current_attack_data.projectile_spread_angles
	if spread.is_empty():
		spread = [0.0]

	var parent_tree: Node = character.get_parent() if character.get_parent() else character
	var aerial_offset: float = current_attack_data.aerial_projectile_angle_offset if not character.is_on_floor() else 0.0

	if character.is_megaman() and current_attack_data.id == "megaman_special_down":
		if character.leaf_shield_timer > 0.0:
			character.consume_leaf_shield()
			var leaf_inst: Node = proj_scene.instantiate()
			parent_tree.add_child(leaf_inst)
			if leaf_inst is Projectile:
				leaf_inst.global_position = spawn_pos
				leaf_inst.setup(current_attack_data, character, Vector2(facing, 0.0), current_attack_data.projectile_speed, current_attack_data.projectile_lifetime)
		else:
			character.activate_leaf_shield(4.5)
		return

	if character.is_megaman() and current_attack_data.id == "megaman_special_neutral":
		var in_vec: Vector2 = character.current_input.movement if character.current_input else Vector2.ZERO
		var dir_2d := Vector2(facing, 0.0)
		if in_vec.length() > 0.25:
			dir_2d = Vector2(roundf(in_vec.x), -roundf(in_vec.y))
			if dir_2d.length_squared() < 0.01:
				dir_2d = Vector2(facing, 0.0)
			else:
				dir_2d = dir_2d.normalized()
		var blade_inst: Node = proj_scene.instantiate()
		parent_tree.add_child(blade_inst)
		if blade_inst is Projectile:
			blade_inst.global_position = spawn_pos
			blade_inst.setup(current_attack_data, character, dir_2d, current_attack_data.projectile_speed, current_attack_data.projectile_lifetime)
		return

	if character.is_sans() and current_attack_data.id == "sans_special_down":
		var spawn_on_left: bool = character.global_position.x <= 0.0
		var wall_spawn_pos := Vector2(-360.0 if spawn_on_left else 360.0, -120.0)
		var wall_dir := Vector2(1.0, 0.0) if spawn_on_left else Vector2(-1.0, 0.0)
		var wall_inst: Node = proj_scene.instantiate()
		parent_tree.add_child(wall_inst)
		if wall_inst is Projectile:
			wall_inst.global_position = wall_spawn_pos
			wall_inst.setup(
				current_attack_data,
				character,
				wall_dir,
				current_attack_data.projectile_speed,
				current_attack_data.projectile_lifetime
			)
		return

	for angle_offset_deg in spread:
		var proj_inst: Node = proj_scene.instantiate()
		parent_tree.add_child(proj_inst)
		if proj_inst is Projectile:
			proj_inst.global_position = spawn_pos
			var base_angle_rad: float = 0.0 if facing > 0.0 else PI
			var combined_angle_deg: float = (angle_offset_deg + aerial_offset) * facing
			var angle_rad: float = base_angle_rad + deg_to_rad(combined_angle_deg)
			proj_inst.setup(
				current_attack_data,
				character,
				Vector2(cos(angle_rad), sin(angle_rad)),
				current_attack_data.projectile_speed,
				current_attack_data.projectile_lifetime
			)

func _start_freddy_throw_choice(impact: ImpactData) -> void:
	if impact == null or not is_instance_valid(impact.target):
		return

	_freddy_throw_active = true
	_freddy_throw_timer = 5.0
	_freddy_grabbed_defender = impact.target as Node2D
	_freddy_throw_input_grace = 0.35  # 350ms de gracia para que el jugador suelte "arriba"

	if hitbox_is_active:
		hitbox_is_active = false
		if character and character.hitbox:
			character.hitbox.set_deferred("monitoring", false)

	if character:
		character.velocity = Vector2.ZERO
	if is_instance_valid(_freddy_grabbed_defender):
		_freddy_grabbed_defender.velocity = Vector2.ZERO
		var facing: float = character.get_facing_direction() if character else 1.0
		_freddy_grabbed_defender.global_position = character.global_position + Vector2(facing * 32.0, -4.0)
		if "state_machine" in _freddy_grabbed_defender and _freddy_grabbed_defender.state_machine:
			_freddy_grabbed_defender.state_machine.transition_to("Hit", {
				"knockback": Vector2.ZERO,
				"hitstun_frames": 360,
				"hitlag_frames": 360,
				"knockback_scalar": 0.0
			})

	var prompt_script = load("res://characters/freddy_ssj3/freddy_throw_prompt.gd")
	if prompt_script and character:
		_freddy_throw_prompt = Node2D.new()
		_freddy_throw_prompt.set_script(prompt_script)
		_freddy_throw_prompt.setup(character.player_id, 5.0)
		character.add_child(_freddy_throw_prompt)

func _process_freddy_throw_choice(delta: float) -> void:
	if not _freddy_throw_active:
		return

	if character:
		character.velocity = Vector2.ZERO
	if is_instance_valid(_freddy_grabbed_defender) and character:
		_freddy_grabbed_defender.velocity = Vector2.ZERO
		var facing: float = character.get_facing_direction()
		_freddy_grabbed_defender.global_position = character.global_position + Vector2(facing * 32.0, -4.0)

	_freddy_throw_timer -= delta

	# Período de gracia: NO leer input direccional hasta que el jugador suelte las teclas
	# para evitar que mantener "arriba" (del Up+Special) lance automáticamente hacia arriba.
	if _freddy_throw_input_grace > 0.0:
		var move_vec_grace: Vector2 = character.current_input.movement if character else Vector2.ZERO
		if absf(move_vec_grace.x) < 0.2 and absf(move_vec_grace.y) < 0.2:
			# El jugador ya soltó el stick/teclas → activar lectura inmediata
			_freddy_throw_input_grace = 0.0
		else:
			_freddy_throw_input_grace -= delta
			if _freddy_throw_prompt:
				_freddy_throw_prompt.update_time(_freddy_throw_timer)
			if _freddy_throw_timer <= 0.0:
				_cancel_freddy_throw_timeout()
			return

	if _freddy_throw_prompt:
		_freddy_throw_prompt.update_time(_freddy_throw_timer)

	# Leer la entrada de movimiento (WASD / stick / flechas según jugador)
	var move_vec: Vector2 = character.current_input.movement if character else Vector2.ZERO
	var chosen_dir: String = ""

	if absf(move_vec.x) > 0.45 or absf(move_vec.y) > 0.45:
		if absf(move_vec.y) >= absf(move_vec.x):
			chosen_dir = "up" if move_vec.y > 0.0 else "down"
		else:
			chosen_dir = "right" if move_vec.x > 0.0 else "left"

	if _freddy_throw_prompt:
		_freddy_throw_prompt.set_highlight(chosen_dir)

	if chosen_dir != "":
		_execute_freddy_throw(chosen_dir)
		return

	if _freddy_throw_timer <= 0.0:
		_cancel_freddy_throw_timeout()
		return

func _execute_freddy_throw(dir_name: String) -> void:
	if _freddy_throw_prompt:
		_freddy_throw_prompt.dismiss()
		_freddy_throw_prompt = null
	_freddy_throw_active = false

	if not is_instance_valid(_freddy_grabbed_defender):
		_exit_to_next_state()
		return

	var facing: float = character.get_facing_direction() if character else 1.0
	var throw_kb := Vector2.ZERO

	match dir_name:
		"up":
			throw_kb = Vector2(0.0, -22.0 * Constants.UNIT_SIZE)
		"down":
			throw_kb = Vector2(0.0, 24.0 * Constants.UNIT_SIZE)
		"left":
			throw_kb = Vector2(-21.0 * Constants.UNIT_SIZE, -5.0 * Constants.UNIT_SIZE)
		"right":
			throw_kb = Vector2(21.0 * Constants.UNIT_SIZE, -5.0 * Constants.UNIT_SIZE)

	var throw_dmg: float = 14.0
	Events.camera_shake_requested.emit(12.0)

	var impact := ImpactData.new()
	impact.attacker = character
	impact.target = _freddy_grabbed_defender
	impact.attacker_id = character.player_id if character else 1
	impact.target_id = _freddy_grabbed_defender.player_id if ("player_id" in _freddy_grabbed_defender) else 2
	impact.attack_data = current_attack_data
	impact.damage = throw_dmg
	impact.knockback_vector = throw_kb
	impact.knockback_magnitude = throw_kb.length() / Constants.UNIT_SIZE
	impact.hitstun_frames = 48
	impact.hitlag_frames = 4
	impact.attacker_facing = facing

	if _freddy_grabbed_defender.has_method("on_impact_received"):
		_freddy_grabbed_defender.on_impact_received(impact)

	_freddy_grabbed_defender = null
	frame_cursor = active_end_frame + 1
	_sync_frame_phase()

func _cancel_freddy_throw_timeout() -> void:
	if _freddy_throw_prompt:
		_freddy_throw_prompt.dismiss()
		_freddy_throw_prompt = null
	_freddy_throw_active = false

	if is_instance_valid(_freddy_grabbed_defender):
		if "state_machine" in _freddy_grabbed_defender and _freddy_grabbed_defender.state_machine:
			var def_on_floor: bool = _freddy_grabbed_defender.is_on_floor() if _freddy_grabbed_defender.has_method("is_on_floor") else false
			_freddy_grabbed_defender.state_machine.transition_to("Idle" if def_on_floor else "Fall")
		_freddy_grabbed_defender = null

	_exit_to_next_state()

func exit() -> void:
	if _freddy_throw_prompt:
		_freddy_throw_prompt.dismiss()
		_freddy_throw_prompt = null
	_freddy_throw_active = false
	if is_instance_valid(_freddy_grabbed_defender):
		if "state_machine" in _freddy_grabbed_defender and _freddy_grabbed_defender.state_machine:
			var def_on_floor: bool = _freddy_grabbed_defender.is_on_floor() if _freddy_grabbed_defender.has_method("is_on_floor") else false
			_freddy_grabbed_defender.state_machine.transition_to("Idle" if def_on_floor else "Fall")
		_freddy_grabbed_defender = null

	if character and character.hitbox and character.hitbox.hit_confirmed.is_connected(_on_hitbox_hit_confirmed):
		character.hitbox.hit_confirmed.disconnect(_on_hitbox_hit_confirmed)
	if hitbox_is_active:
		hitbox_is_active = false
		if character:
			character.deactivate_hitbox()
	if _is_vaulting_behind and character:
		_is_vaulting_behind = false
		character.set_facing_direction(-character.get_facing_direction(), true)

func _exit_to_next_state() -> void:
	if character == null:
		return
	if character.is_on_floor():
		var input_vec: Vector2 = character.get_input_vector()
		state_machine.transition_to("Run" if absf(input_vec.x) > 0.15 else "Idle")
	else:
		state_machine.transition_to("Fall")
#endregion
