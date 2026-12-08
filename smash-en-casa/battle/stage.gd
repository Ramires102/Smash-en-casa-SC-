# ==============================================================================
# Stage — Escenario de Batalla Híbrido ( Geometría Visual 3D + Colisión 2D )
# ==============================================================================
# Gestiona los límites mortales del mapa (BlastZone2D), los puntos de aparición
# de hasta 4 jugadores y las animaciones ambientales del decorado 3D.
# ==============================================================================
class_name Stage
extends Node3D

signal blast_zone_entered(body: Node)

@export var stage_name: String = "Santuario Astral"
@export var blast_left: float = -780.0
@export var blast_right: float = 780.0
@export var blast_top: float = -650.0
@export var blast_bottom: float = 550.0

@onready var blast_zone_2d: Area2D = get_node_or_null("StageColliders2D/BlastZone2D")
@onready var celestial_ring: Node3D = get_node_or_null("BackgroundDeco/CelestialRing")
@onready var core_crystal: Node3D = get_node_or_null("MainPlatform/CoreCrystal")

var _anim_time: float = 0.0
var _upgrade_anim_nodes: Dictionary = {}

func _ready() -> void:
	if blast_zone_2d == null:
		blast_zone_2d = get_node_or_null("BlastZone2D")
	if blast_zone_2d and not blast_zone_2d.body_entered.is_connected(_on_blast_zone_body_entered):
		blast_zone_2d.body_entered.connect(_on_blast_zone_body_entered)
	StageVisualUpgrader.apply_details(self, _upgrade_anim_nodes)

func _process(delta: float) -> void:
	_anim_time += delta
	if celestial_ring:
		celestial_ring.rotate_z(delta * 0.04)
	if core_crystal:
		core_crystal.rotate_y(delta * 0.5)
		core_crystal.position.y = -2.3 + sin(_anim_time * 1.2) * 0.08
	_process_upgrade_animations(delta)

func _process_upgrade_animations(delta: float) -> void:
	if _upgrade_anim_nodes.has("astral_inner_ring"):
		var r: Node3D = _upgrade_anim_nodes["astral_inner_ring"]
		if is_instance_valid(r):
			r.rotate_z(-delta * 0.12)
	if _upgrade_anim_nodes.has("astral_lanterns"):
		var lanterns: Array = _upgrade_anim_nodes["astral_lanterns"]
		for i in range(lanterns.size()):
			var l: Node3D = lanterns[i]
			if is_instance_valid(l):
				l.position.y += sin(_anim_time * 1.5 + float(i) * 1.3) * delta * 0.12
	if _upgrade_anim_nodes.has("cyber_leds"):
		var leds: Array = _upgrade_anim_nodes["cyber_leds"]
		for i in range(leds.size()):
			var led: MeshInstance3D = leds[i]
			if is_instance_valid(led):
				var pulse := 0.5 + 0.5 * sin(_anim_time * 3.0 + float(i) * 0.7)
				led.scale.x = 0.85 + pulse * 0.25
	if _upgrade_anim_nodes.has("volcano_lava"):
		var lava: Node3D = _upgrade_anim_nodes["volcano_lava"]
		if is_instance_valid(lava):
			lava.position.y = -10.5 + sin(_anim_time * 0.8) * 0.12

func _on_blast_zone_body_entered(body: Node) -> void:
	if body is Character and body.is_inside_tree() and body.visible:
		if body.state_machine and body.state_machine.current_state:
			if body.state_machine.current_state.name.to_lower() == "death":
				return
		blast_zone_entered.emit(body)

func get_spawn_position(player_id: int) -> Vector2:
	return get_default_spawn_position(player_id)

static func get_default_spawn_position(player_id: int) -> Vector2:
	match player_id:
		1: return Vector2(-170.0, -80.0)
		2: return Vector2(170.0, -80.0)
		3: return Vector2(-65.0, -80.0)
		4: return Vector2(65.0, -80.0)
		_: return Vector2(0.0, -80.0)
