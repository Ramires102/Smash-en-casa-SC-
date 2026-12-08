# ==============================================================================
# BoneProjectile — Hueso Giratorio (Sans Side Special)
# ==============================================================================
# Proyectil lineal que rota su malla 3D continuamente mientras viaja y reproduce
# el efecto de sonido clásico al ser invocado.
# ==============================================================================
class_name BoneProjectile
extends Projectile

const BONE_SFX: AudioStream = preload("res://assets/audio/sfx/undertale_bone.wav")

@export var rotation_speed: float = 16.0
@onready var bone_spinner: Node3D = get_node_or_null("Visual3D/BoneSpinner")
@onready var bone_mesh: MeshInstance3D = get_node_or_null("Visual3D/BoneSpinner/MeshInstance3D")

func setup(data: AttackData, attacker: Node2D, direction: Vector2, custom_speed: float, max_lifetime: float) -> void:
	super.setup(data, attacker, direction, custom_speed, max_lifetime)
	# El hueso horizontal recto (sin inclinación) brilla en Azul Undertale
	if bone_mesh and absf(direction.y) < 0.08:
		var mat := bone_mesh.material_override as StandardMaterial3D
		if mat:
			var unique_mat := mat.duplicate() as StandardMaterial3D
			unique_mat.albedo_color = Color(0.15, 0.82, 1.0, 1.0)
			unique_mat.emission = Color(0.10, 0.72, 1.0, 1.0)
			unique_mat.emission_energy_multiplier = 1.6
			bone_mesh.material_override = unique_mat

func _ready() -> void:
	super._ready()
	if BONE_SFX:
		AudioManager.play_sfx(BONE_SFX, randf_range(0.95, 1.1))

func _process(delta: float) -> void:
	super._process(delta)
	if bone_spinner and not is_time_frozen:
		bone_spinner.rotate_z(rotation_speed * delta)
