extends Projectile

@export var tumble_speed: float = 16.0

func _process(delta: float) -> void:
	super._process(delta)
	if visual_3d:
		visual_3d.rotate_z(-tumble_speed * delta * (1.0 if velocity.x >= 0 else -1.0))
