# ==============================================================================
# SpikeBallProjectile — Trampa con Púas Parabólica (Hornet Neutral Special)
# ==============================================================================
# Proyectil pesado afectado por gravedad que rebota hasta 2 veces contra el
# suelo del escenario (capa de colisión 1) antes de desaparecer.
# ==============================================================================
class_name SpikeBallProjectile
extends Projectile

const GRAVITY_PULL: float = 980.0
const BOUNCE_RESTITUTION: float = 0.55
const STAGE_COLLISION_MASK: int = 1

var bounces_left: int = 2

func setup(data: AttackData, attacker: Node2D, direction: Vector2, custom_speed: float, max_lifetime: float) -> void:
	super.setup(data, attacker, direction, custom_speed, max_lifetime)
	var base_speed: float = (custom_speed * Constants.UNIT_SIZE) if custom_speed > 0.0 else 460.0
	var is_spread: bool = data != null and data.projectile_spread_angles.size() > 1
	if is_spread:
		var launch_dir: Vector2 = direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
		velocity = launch_dir * base_speed + Vector2(0.0, -90.0)
	else:
		var dir_x: float = signf(direction.x) if absf(direction.x) > 0.01 else 1.0
		velocity = Vector2(dir_x * base_speed, -340.0)
	original_velocity = velocity

func _sync_visual() -> void:
	if visual_3d:
		visual_3d.position = Utils.pos_2d_to_3d(global_position)

func _physics_process(delta: float) -> void:
	if _spawn_clear_timer > 0.0:
		_spawn_clear_timer -= delta
		if _spawn_clear_timer <= 0.0 and Events.is_time_stopped:
			is_time_frozen = true
			velocity = Vector2.ZERO

	if is_time_frozen:
		return

	_time_alive += delta
	if _time_alive >= lifetime:
		queue_free()
		return

	velocity.y += GRAVITY_PULL * delta
	var prev_pos: Vector2 = global_position
	global_position += velocity * delta

	if visual_3d:
		var spin_dir: float = signf(velocity.x) if velocity.x != 0.0 else 1.0
		visual_3d.rotation.z += 9.5 * delta * spin_dir

	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var ray_len: float = maxf(20.0, absf(velocity.y * delta) + 14.0)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		prev_pos,
		global_position + Vector2(0.0, ray_len),
		STAGE_COLLISION_MASK
	)
	var hit_result: Dictionary = space_state.intersect_ray(query)
	if not hit_result.is_empty() and velocity.y > 0.0 and bounces_left > 0:
		global_position.y = hit_result["position"].y - 14.0
		velocity.y = -velocity.y * BOUNCE_RESTITUTION
		velocity.x *= 0.82
		bounces_left -= 1
		Events.camera_shake_requested.emit(4.0)
