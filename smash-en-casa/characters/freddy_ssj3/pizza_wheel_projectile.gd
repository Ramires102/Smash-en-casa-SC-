extends Projectile

@export var spin_speed: float = 24.0

func _process(delta: float) -> void:
	super._process(delta)
	if visual_3d:
		visual_3d.rotate_z(-spin_speed * delta * (1.0 if velocity.x >= 0 else -1.0))
