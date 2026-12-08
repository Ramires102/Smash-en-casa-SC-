# ==============================================================================
# CombatVfxController — Generador y Animador de Efectos Visuales 3D de Combate
# ==============================================================================
# Construye mallas geométricas 3D sin iluminación (arcos de corte, conos de Ki,
# pilares de hueso y estelas de seda de Hornet) dentro de Humanoid/CombatVfxGroup
# y las muestra/oculta dinámicamente según el vfx_type del ataque activo.
# ==============================================================================
class_name CombatVfxController
extends RefCounted

var vfx_group: Node3D = null

var _slash_arc_mesh: MeshInstance3D
var _beam_group: Node3D
var _bone_pillar_group: Node3D
var _stardust_orb_mesh: MeshInstance3D
var _charge_ring_mesh: MeshInstance3D
var _spiral_vortex_group: Node3D
var _ki_knee_cone_group: Node3D
var _somersault_vortex_group: Node3D
var _elbow_slash_beam_group: Node3D
var _kick_crescent_arc_group: Node3D
var _divekick_vfx_group: Node3D

var _silk_thrust_starburst_group: Node3D
var _silk_buzzsaw_group: Node3D
var _silk_dair_drill_group: Node3D
var _silk_spear_beam_group: Node3D
var _silk_dome_eruption_group: Node3D
var _silk_nair_surround_group: Node3D
var _silk_grapple_up_group: Node3D
var _silk_gossamer_storm_group: Node3D

var _freddy_claw_slash_group: Node3D
var _freddy_mic_shockwave_group: Node3D
var _freddy_scooper_group: Node3D
var _freddy_plummet_group: Node3D
var _freddy_hat_pop_group: Node3D
var _freddy_sonic_screech_group: Node3D
var _sans_snap_spark_group: Node3D
var _sans_twin_bones_group: Node3D
var _sans_bone_gatling_group: Node3D
var _sans_giant_bone_bat_group: Node3D
var _sans_floor_bone_ambush_group: Node3D
var _sans_blue_stop_wave_group: Node3D
var _sans_bone_carousel_group: Node3D
var _sans_bone_jaw_crusher_group: Node3D
var _sans_trombone_blast_group: Node3D
var _sans_ceiling_bone_rain_group: Node3D
var _sans_karma_scythe_group: Node3D
var _sans_blaster_rune_halo_group: Node3D
var _sans_bone_portal_rift_group: Node3D
var _sans_shortcut_glitch_group: Node3D
var _sans_blue_soul_cage_group: Node3D
var _sans_bad_time_eye_attach: BoneAttachment3D
var _sans_bad_time_eye_orb: MeshInstance3D
var _sans_eye_pulse_time: float = 0.0
var sans_jab2_height_m: float = 1.8
var sans_jab2_fwd_m: float = 1.1
var sans_jab2_floor_y_m: float = -0.85
var _owner_character: Node = null
var _mm_leaf_shield_group: Node3D
var _mm_buster_muzzle_group: Node3D
var _mm_flame_sword_group: Node3D
var _mm_slash_claw_group: Node3D
var _mm_air_shooter_group: Node3D
var _mm_hard_knuckle_group: Node3D
var _mm_mega_upper_group: Node3D
var _mm_slide_dust_group: Node3D

#region Construcción e Inicialización del Grupo VFX
func build_for_character(character: Node) -> void:
	if character == null:
		return
	_owner_character = character
	var humanoid: Node3D = character.get_node_or_null("Humanoid") as Node3D
	if humanoid == null:
		return
	var old_vfx: Node = humanoid.get_node_or_null("CombatVfxGroup")
	if old_vfx:
		old_vfx.queue_free()

	vfx_group = Node3D.new()
	vfx_group.name = "CombatVfxGroup"
	humanoid.add_child(vfx_group)

	_slash_arc_mesh = _create_torus_mesh(0.68, 0.08, Color(0.98, 0.75, 0.14, 0.88))
	_charge_ring_mesh = _create_torus_mesh(0.45, 0.025, Color(0.98, 0.75, 0.14, 0.75))
	_stardust_orb_mesh = _create_sphere_mesh(0.65, Color(0.98, 0.75, 0.14, 0.82))
	_beam_group = _create_beam_group()
	_bone_pillar_group = _create_bone_pillar_group()
	_spiral_vortex_group = _create_spiral_vortex_group()
	_ki_knee_cone_group = _create_ki_knee_cone_group()
	_somersault_vortex_group = _create_somersault_vortex_group()
	_elbow_slash_beam_group = _create_elbow_slash_beam_group()
	_kick_crescent_arc_group = _create_kick_crescent_arc_group()
	_divekick_vfx_group = _create_divekick_vfx_group()

	_silk_thrust_starburst_group = _create_silk_thrust_starburst_group()
	_silk_buzzsaw_group = _create_silk_buzzsaw_group()
	_silk_dair_drill_group = _create_silk_dair_drill_group()
	_silk_spear_beam_group = _create_silk_spear_beam_group()
	_silk_dome_eruption_group = _create_silk_dome_eruption_group()
	_silk_nair_surround_group = _create_silk_nair_surround_group()
	_silk_grapple_up_group = _create_silk_grapple_up_group()
	_silk_gossamer_storm_group = _create_silk_gossamer_storm_group()

	_freddy_claw_slash_group = _create_freddy_claw_slash_group()
	_freddy_mic_shockwave_group = _create_freddy_mic_shockwave_group()
	_freddy_scooper_group = _create_freddy_scooper_group()
	_freddy_plummet_group = _create_freddy_plummet_group()
	_freddy_hat_pop_group = _create_freddy_hat_pop_group()
	_freddy_sonic_screech_group = _create_freddy_sonic_screech_group()

	_sans_snap_spark_group = _create_sans_snap_spark_group()
	_sans_twin_bones_group = _create_sans_twin_bones_group()
	_sans_bone_gatling_group = _create_sans_bone_gatling_group()
	_sans_giant_bone_bat_group = _create_sans_giant_bone_bat_group()
	_sans_floor_bone_ambush_group = _create_sans_floor_bone_ambush_group()
	_sans_blue_stop_wave_group = _create_sans_blue_stop_wave_group()
	_sans_bone_carousel_group = _create_sans_bone_carousel_group()
	_sans_bone_jaw_crusher_group = _create_sans_bone_jaw_crusher_group()
	_sans_trombone_blast_group = _create_sans_trombone_blast_group()
	_sans_ceiling_bone_rain_group = _create_sans_ceiling_bone_rain_group()
	_sans_karma_scythe_group = _create_sans_karma_scythe_group()
	_sans_blaster_rune_halo_group = _create_sans_blaster_rune_halo_group()
	_sans_bone_portal_rift_group = _create_sans_bone_portal_rift_group()
	_sans_shortcut_glitch_group = _create_sans_shortcut_glitch_group()
	_sans_blue_soul_cage_group = _create_sans_blue_soul_cage_group()
	_mm_leaf_shield_group = _create_mm_leaf_shield_group()
	_mm_buster_muzzle_group = _create_mm_buster_muzzle_group()
	_mm_flame_sword_group = _create_mm_flame_sword_group()
	_mm_slash_claw_group = _create_mm_slash_claw_group()
	_mm_air_shooter_group = _create_mm_air_shooter_group()
	_mm_hard_knuckle_group = _create_mm_hard_knuckle_group()
	_mm_mega_upper_group = _create_mm_mega_upper_group()
	_mm_slide_dust_group = _create_mm_slide_dust_group()

	for node in [
		_slash_arc_mesh, _charge_ring_mesh, _stardust_orb_mesh, _beam_group, _bone_pillar_group,
		_spiral_vortex_group, _ki_knee_cone_group, _somersault_vortex_group,
		_elbow_slash_beam_group, _kick_crescent_arc_group, _divekick_vfx_group,
		_silk_thrust_starburst_group, _silk_buzzsaw_group, _silk_dair_drill_group,
		_silk_spear_beam_group, _silk_dome_eruption_group, _silk_nair_surround_group,
		_silk_grapple_up_group, _silk_gossamer_storm_group,
		_freddy_claw_slash_group, _freddy_mic_shockwave_group, _freddy_scooper_group,
		_freddy_plummet_group, _freddy_hat_pop_group, _freddy_sonic_screech_group,
		_sans_snap_spark_group, _sans_twin_bones_group, _sans_bone_gatling_group,
		_sans_giant_bone_bat_group, _sans_floor_bone_ambush_group, _sans_blue_stop_wave_group,
		_sans_bone_carousel_group, _sans_bone_jaw_crusher_group, _sans_trombone_blast_group,
		_sans_ceiling_bone_rain_group, _sans_karma_scythe_group, _sans_blaster_rune_halo_group,
		_sans_bone_portal_rift_group, _sans_shortcut_glitch_group, _sans_blue_soul_cage_group,
		_mm_leaf_shield_group, _mm_buster_muzzle_group, _mm_flame_sword_group,
		_mm_slash_claw_group, _mm_air_shooter_group, _mm_hard_knuckle_group,
		_mm_mega_upper_group, _mm_slide_dust_group
	]:
		node.visible = false
		vfx_group.add_child(node)

	_setup_sans_bad_time_eye(humanoid, character)

func hide_all() -> void:
	if vfx_group == null or not is_instance_valid(vfx_group):
		return
	for child in vfx_group.get_children():
		if child is Node3D:
			child.visible = false
	if is_instance_valid(_sans_bad_time_eye_orb):
		_sans_bad_time_eye_orb.visible = false
#endregion

#region Actualización por Frame según Fase de Ataque
func update(
	elapsed: float,
	is_gogeta: bool,
	active_state_name: String,
	active_attack: AttackData,
	attack_phase: String
) -> void:
	if vfx_group == null or not is_instance_valid(vfx_group):
		return
	hide_all()

	if is_instance_valid(_owner_character) and "leaf_shield_timer" in _owner_character and _owner_character.leaf_shield_timer > 0.0:
		if is_instance_valid(_mm_leaf_shield_group):
			_mm_leaf_shield_group.visible = true
			_mm_leaf_shield_group.position = Vector3(0.0, 0.15, 0.0)
			_mm_leaf_shield_group.rotation = Vector3(0.0, elapsed * 10.0, elapsed * 6.0)

	if is_instance_valid(_sans_bad_time_eye_orb) and active_state_name == "Attack" and active_attack != null:
		if active_attack.is_special_attack or active_attack.id == "sans_dair" or active_attack.vfx_type == "sans_blue_stop_wave":
			_sans_bad_time_eye_orb.visible = true
			var eye_alt: bool = int(elapsed * 18.0) % 2 == 0
			var eye_col := Color(0.10, 0.90, 1.0, 0.95) if eye_alt else Color(1.0, 0.92, 0.15, 0.95)
			_set_mesh_color(_sans_bad_time_eye_orb, eye_col)
			var ep: float = 0.85 + sin(elapsed * 40.0) * 0.25
			_sans_bad_time_eye_orb.scale = Vector3(ep, ep, ep * 1.4)

	if is_gogeta and active_state_name == "Run":
		_charge_ring_mesh.visible = true
		_charge_ring_mesh.position = Vector3(0.0, 0.95, -0.22)
		_charge_ring_mesh.scale = Vector3.ONE * (0.65 + sin(elapsed * 18.0) * 0.12)
		_charge_ring_mesh.rotation = Vector3(0.35, 0.0, elapsed * 12.0)
		return

	if active_state_name != "Attack" or active_attack == null:
		return
	if active_attack.vfx_type.is_empty() or active_attack.vfx_type == "none":
		return

	var off_x: float = active_attack.hitbox_offset.x
	var off_y: float = active_attack.hitbox_offset.y
	var rad: float = active_attack.hitbox_radius if active_attack.hitbox_radius > 0.0 else 0.75

	if attack_phase == "startup":
		_charge_ring_mesh.visible = true
		var is_silk_vfx: bool = active_attack.vfx_type.begins_with("silk_")
		var is_sans_vfx: bool = active_attack.vfx_type.begins_with("sans_")
		var charge_col := Color(0.98, 0.75, 0.14, 0.75)
		if is_silk_vfx:
			charge_col = Color(1.0, 0.92, 0.94, 0.85)
		elif is_sans_vfx:
			charge_col = Color(0.18, 0.80, 1.0, 0.85)
		_set_mesh_color(_charge_ring_mesh, charge_col)
		_charge_ring_mesh.position = Vector3(off_x * 0.25 if is_silk_vfx else 0.0, off_y, 0.15 if is_silk_vfx else 0.25)
		_charge_ring_mesh.scale = Vector3.ONE * (0.35 + sin(elapsed * 25.0) * 0.12)
		_charge_ring_mesh.rotation = Vector3(0.0, 0.0, elapsed * 10.0)
		return

	if attack_phase != "active":
		return

	match active_attack.vfx_type:
		"spiral_vortex":
			_spiral_vortex_group.visible = true
			_spiral_vortex_group.position = Vector3(0.0, 0.68, 0.12)
			_spiral_vortex_group.rotation = Vector3(0.0, 0.0, elapsed * 32.0)
		"somersault_vortex_blue":
			_somersault_vortex_group.visible = true
			_somersault_vortex_group.position = Vector3(0.0, 1.08, 0.08)
			_somersault_vortex_group.rotation = Vector3(0.0, PI * 0.5, -elapsed * 26.0)
			_somersault_vortex_group.scale = Vector3.ONE * (1.0 + sin(elapsed * 38.0) * 0.06)
		"diagonal_elbow_slash_blue":
			_elbow_slash_beam_group.visible = true
			_elbow_slash_beam_group.position = Vector3(-0.08, 0.96, 0.16)
			_elbow_slash_beam_group.rotation = Vector3(-0.82, 0.0, 0.10)
			var p: float = 1.0 + sin(elapsed * 36.0) * 0.12
			_elbow_slash_beam_group.scale = Vector3(p, 1.05, p)
		"crescent_kick_arc_blue":
			_kick_crescent_arc_group.visible = true
			_kick_crescent_arc_group.position = Vector3(0.0, 1.18, 0.24)
			_kick_crescent_arc_group.rotation = Vector3(0.12, PI * 0.5, 0.35 - elapsed * 6.5)
			var p: float = 1.0 + sin(elapsed * 30.0) * 0.06
			_kick_crescent_arc_group.scale = Vector3(p, p, 1.15)
		"ki_divekick_trail":
			_divekick_vfx_group.visible = true
			_divekick_vfx_group.position = Vector3(-0.16, 0.32, 0.52)
			_divekick_vfx_group.rotation = Vector3(0.72, 0.0, -0.06)
			var p: float = 1.0 + sin(elapsed * 38.0) * 0.08
			_divekick_vfx_group.scale = Vector3(p, p, 1.18)
		"ki_knee_cone":
			_ki_knee_cone_group.visible = true
			_ki_knee_cone_group.position = Vector3(0.0, 1.12, 0.55)
			_ki_knee_cone_group.rotation = Vector3(0.0, 0.0, elapsed * 26.0)
			var p: float = 1.0 + sin(elapsed * 40.0) * 0.10
			_ki_knee_cone_group.scale = Vector3(p, p, 1.15)
		"ki_knee_rising":
			_ki_knee_cone_group.visible = true
			_ki_knee_cone_group.position = Vector3(0.0, 1.38, 0.42)
			_ki_knee_cone_group.rotation = Vector3(-0.85, 0.0, elapsed * 28.0)
			var p: float = 1.0 + sin(elapsed * 42.0) * 0.12
			_ki_knee_cone_group.scale = Vector3(p, p, 1.25)
		"axe_crescent_blue":
			_slash_arc_mesh.visible = true
			_set_mesh_color(_slash_arc_mesh, Color(0.22, 0.74, 0.97, 0.90))
			_slash_arc_mesh.position = Vector3(0.0, 1.25, 0.78)
			_slash_arc_mesh.rotation = Vector3(0.0, PI * 0.5, -0.35 - elapsed * 14.0)
			_slash_arc_mesh.scale = Vector3(1.48, 1.48, 1.85)
		"downward_punch_arc":
			_slash_arc_mesh.visible = true
			_set_mesh_color(_slash_arc_mesh, Color(0.98, 0.75, 0.14, 0.90))
			_slash_arc_mesh.position = Vector3(0.0, off_y, off_x * 0.85)
			_slash_arc_mesh.rotation = Vector3(0.0, PI * 0.5, -1.05 - elapsed * 6.0)
			_slash_arc_mesh.scale = Vector3(rad * 1.35, rad * 1.35, rad * 1.45)
		"ki_beam", "gaster_beam":
			_beam_group.visible = true
			_beam_group.position = Vector3(0.0, off_y, 0.65)
			_beam_group.rotation = Vector3(0.0, -PI * 0.5, 0.0)
			var p: float = 1.0 + sin(elapsed * 45.0) * 0.18
			_beam_group.scale = Vector3(1.0, p, p)
		"bone_spike":
			_bone_pillar_group.visible = true
			_bone_pillar_group.position = Vector3(0.0, maxf(0.2, off_y - 0.35), off_x)
			_bone_pillar_group.rotation = Vector3(0.0, -PI * 0.5, 0.0)
		"stardust_orb", "gravity_slam", "teleport_burst", "foxy_dash_burst":
			_stardust_orb_mesh.visible = true
			_stardust_orb_mesh.position = Vector3(0.0, off_y, off_x)
			_stardust_orb_mesh.scale = Vector3.ONE * (rad * (0.85 + sin(elapsed * 30.0) * 0.15))
			_set_mesh_color(_stardust_orb_mesh, Color(0.15, 0.39, 0.92, 0.82) if active_attack.vfx_type == "gravity_slam" else (Color(0.95, 0.35, 0.12, 0.88) if active_attack.vfx_type == "foxy_dash_burst" else Color(0.98, 0.75, 0.14, 0.82)))
		"silk_thrust_starburst":
			_silk_thrust_starburst_group.visible = true
			_silk_thrust_starburst_group.position = Vector3(off_x, off_y, 0.05)
			var p: float = 1.0 + sin(elapsed * 45.0) * 0.12
			_silk_thrust_starburst_group.scale = Vector3(p, p, 1.0)
		"silk_buzzsaw":
			_silk_buzzsaw_group.visible = true
			_silk_buzzsaw_group.position = Vector3(0.0, 0.75, 0.05)
			_silk_buzzsaw_group.rotation.z = elapsed * 42.0
			var p: float = 1.0 + sin(elapsed * 35.0) * 0.08
			_silk_buzzsaw_group.scale = Vector3(p, p, 1.0)
		"silk_dair_drill":
			_silk_dair_drill_group.visible = true
			_silk_dair_drill_group.position = Vector3(off_x * 0.85, off_y * 0.85, 0.05)
			# Apunta en diagonal hacia abajo-adelante (+X, -Y) siguiendo la picada de Silksong
			_silk_dair_drill_group.rotation = Vector3(0.0, 0.0, -PI * 0.30)
			var p: float = 1.0 + sin(elapsed * 42.0) * 0.10
			_silk_dair_drill_group.scale = Vector3(p, p, 1.15)
		"silk_spear_beam":
			_silk_spear_beam_group.visible = true
			_silk_spear_beam_group.position = Vector3(0.15, off_y, 0.05)
			var p: float = 1.0 + sin(elapsed * 36.0) * 0.08
			_silk_spear_beam_group.scale = Vector3(1.0, p, p)
		"silk_dome_eruption":
			_silk_dome_eruption_group.visible = true
			_silk_dome_eruption_group.position = Vector3(0.0, -0.78, 0.05)
			var p: float = clampf(elapsed * 14.0, 0.35, 1.15)
			_silk_dome_eruption_group.scale = Vector3(p, p, p)
		"silk_nair_surround":
			_silk_nair_surround_group.visible = true
			_silk_nair_surround_group.position = Vector3(0.0, 0.12, 0.05)
			_silk_nair_surround_group.rotation = Vector3(elapsed * 24.0, elapsed * 30.0, elapsed * 18.0)
		"silk_grapple_up":
			_silk_grapple_up_group.visible = true
			_silk_grapple_up_group.position = Vector3(0.15, 0.25, 0.05)
			var p: float = 1.0 + sin(elapsed * 40.0) * 0.08
			_silk_grapple_up_group.scale = Vector3(p, 1.0, p)
		"silk_gossamer_storm":
			_silk_gossamer_storm_group.visible = true
			_silk_gossamer_storm_group.position = Vector3(0.0, 0.15, 0.05)
			_silk_gossamer_storm_group.rotation = Vector3(elapsed * 18.0, elapsed * 26.0, -elapsed * 22.0)
			var p: float = clampf(0.55 + elapsed * 7.5, 0.55, 1.12) + sin(elapsed * 48.0) * 0.05
			_silk_gossamer_storm_group.scale = Vector3(p, p, p)
		"silk_fsmash", "silk_needle_lunge":
			_silk_thrust_starburst_group.visible = true
			_silk_thrust_starburst_group.position = Vector3(off_x * 0.9, off_y, 0.05)
			var p: float = 1.12 + sin(elapsed * 42.0) * 0.12
			_silk_thrust_starburst_group.scale = Vector3(p * 1.25, p * 0.85, 1.0)
		"silk_slash_whip", "silk_slash_up", "silk_slash_low", "silk_bair_whip":
			_slash_arc_mesh.visible = true
			_set_mesh_color(_slash_arc_mesh, Color(1.0, 0.96, 0.97, 0.96))
			var rot_z: float = deg_to_rad(active_attack.angle_degrees - 45.0) if active_attack.angle_degrees != 0.0 else 0.0
			_slash_arc_mesh.position = Vector3(off_x * 0.82, off_y, 0.05)
			_slash_arc_mesh.rotation = Vector3(0.0, 0.0, rot_z - elapsed * 12.0)
			_slash_arc_mesh.scale = Vector3.ONE * (rad * 1.25)
		"freddy_animatronic_claw":
			_freddy_claw_slash_group.visible = true
			_freddy_claw_slash_group.position = Vector3(0.0, off_y, off_x * 0.72)
			var rot_z: float = deg_to_rad(active_attack.angle_degrees - 20.0) if active_attack.angle_degrees != 0.0 else 0.0
			_freddy_claw_slash_group.rotation = Vector3(0.0, PI * 0.5, rot_z - elapsed * 16.0)
			var p: float = 1.0 + sin(elapsed * 45.0) * 0.12
			_freddy_claw_slash_group.scale = Vector3(p * (rad * 1.15), p * (rad * 1.15), p * 1.1)
		"freddy_mic_shockwave":
			_freddy_mic_shockwave_group.visible = true
			_freddy_mic_shockwave_group.position = Vector3(0.0, off_y, off_x * 0.80)
			_freddy_mic_shockwave_group.rotation = Vector3(0.0, PI * 0.5, elapsed * 10.0)
			var p: float = clampf(0.5 + elapsed * 8.5, 0.5, 1.35)
			_freddy_mic_shockwave_group.scale = Vector3(p * rad, p * rad, p)
		"freddy_scooper_ground":
			_freddy_scooper_group.visible = true
			_freddy_scooper_group.position = Vector3(0.0, -0.45, off_x * 0.75)
			_freddy_scooper_group.rotation = Vector3(0.0, PI * 0.5, -0.6 + elapsed * 14.0)
			var p: float = 1.0 + sin(elapsed * 38.0) * 0.08
			_freddy_scooper_group.scale = Vector3(p * (rad * 1.2), p * (rad * 1.2), p * 1.2)
		"freddy_endoskeleton_plummet":
			_freddy_plummet_group.visible = true
			_freddy_plummet_group.position = Vector3(0.0, off_y - 0.2, off_x * 0.4)
			_freddy_plummet_group.rotation = Vector3(0.0, 0.0, elapsed * 8.0)
			var p: float = 1.0 + sin(elapsed * 30.0) * 0.10
			_freddy_plummet_group.scale = Vector3(p, 1.25, p)
		"freddy_hat_spring_burst":
			_freddy_hat_pop_group.visible = true
			_freddy_hat_pop_group.position = Vector3(0.0, 1.28 + elapsed * 1.8, 0.1)
			_freddy_hat_pop_group.rotation = Vector3(0.0, elapsed * 24.0, 0.0)
			var p: float = clampf(0.6 + elapsed * 7.0, 0.6, 1.3)
			_freddy_hat_pop_group.scale = Vector3(p, p * 1.3, p)
		"freddy_sonic_screech":
			_freddy_sonic_screech_group.visible = true
			_freddy_sonic_screech_group.position = Vector3(0.0, 1.35, 0.2)
			_freddy_sonic_screech_group.rotation = Vector3(-0.35, 0.0, elapsed * 18.0)
			var p: float = clampf(0.5 + elapsed * 9.0, 0.5, 1.45) + sin(elapsed * 55.0) * 0.08
			_freddy_sonic_screech_group.scale = Vector3(p * 1.15, p * 1.25, p * 1.15)
		"sans_snap_spark":
			_sans_snap_spark_group.visible = true
			_sans_snap_spark_group.position = Vector3(0.0, off_y + 0.15, off_x * 0.72)
			_sans_snap_spark_group.rotation = Vector3(0.0, elapsed * 18.0, elapsed * 24.0)
			var p: float = 0.65 + sin(elapsed * 55.0) * 0.25
			_sans_snap_spark_group.scale = Vector3.ONE * (p * rad)
		"sans_twin_bones":
			_sans_twin_bones_group.visible = true
			_sans_twin_bones_group.position = Vector3(0.0, sans_jab2_floor_y_m, sans_jab2_fwd_m)
			_sans_twin_bones_group.rotation = Vector3.ZERO
			var rise_t: float = clampf(elapsed * 18.0, 0.25, 1.0)
			_sans_twin_bones_group.scale = Vector3(1.0, sans_jab2_height_m * rise_t, 1.0)
		"sans_bone_gatling":
			_sans_bone_gatling_group.visible = true
			var slam_t: float = clampf(elapsed * 14.0, 0.0, 1.0)
			_sans_bone_gatling_group.position = Vector3(0.0, lerpf(off_y + 0.75, off_y - 0.55, slam_t), off_x * 0.85)
			_sans_bone_gatling_group.rotation = Vector3(PI * 0.45, 0.0, elapsed * 10.0)
			var p: float = 0.95 + sin(elapsed * 45.0) * 0.12
			_sans_bone_gatling_group.scale = Vector3(p, p, p * 1.15)
		"sans_giant_bone_bat":
			_sans_giant_bone_bat_group.visible = true
			_sans_giant_bone_bat_group.position = Vector3(0.0, off_y, off_x * 0.62)
			var swing_a: float = lerpf(-1.2, 0.8, clampf(elapsed * 16.0, 0.0, 1.0))
			_sans_giant_bone_bat_group.rotation = Vector3(0.0, swing_a, 0.0)
			_sans_giant_bone_bat_group.scale = Vector3(rad * 1.2, rad * 1.2, rad * 1.2)
		"sans_floor_bone_ambush":
			_sans_floor_bone_ambush_group.visible = true
			_sans_floor_bone_ambush_group.position = Vector3(0.0, -0.82, off_x * 0.85 + 0.35)
			_sans_floor_bone_ambush_group.rotation = Vector3.ZERO
			var rise: float = clampf(0.35 + elapsed * 14.0, 0.35, 1.25)
			_sans_floor_bone_ambush_group.scale = Vector3(1.0, rise, 1.0)
		"sans_blue_stop_wave":
			_sans_blue_stop_wave_group.visible = true
			_sans_blue_stop_wave_group.position = Vector3(0.0, -0.68, off_x * 0.85 + elapsed * 2.2)
			_sans_blue_stop_wave_group.rotation = Vector3.ZERO
			var p: float = 0.9 + sin(elapsed * 38.0) * 0.10
			_sans_blue_stop_wave_group.scale = Vector3(p * rad, p, p * rad)
		"sans_bone_carousel":
			_sans_bone_carousel_group.visible = true
			_sans_bone_carousel_group.position = Vector3(0.0, 0.25, 0.0)
			_sans_bone_carousel_group.rotation = Vector3(0.22, elapsed * 16.0, elapsed * 5.0)
			var p: float = 0.95 + sin(elapsed * 30.0) * 0.08
			_sans_bone_carousel_group.scale = Vector3.ONE * (p * rad)
		"sans_bone_jaw_crusher":
			_sans_bone_jaw_crusher_group.visible = true
			_sans_bone_jaw_crusher_group.position = Vector3(0.0, off_y + 0.05, off_x * 0.88)
			_sans_bone_jaw_crusher_group.rotation = Vector3.ZERO
			var bite: float = clampf(1.35 - elapsed * 11.0, 0.45, 1.35)
			_sans_bone_jaw_crusher_group.scale = Vector3(rad, bite, rad)
		"sans_trombone_blast":
			_sans_trombone_blast_group.visible = true
			_sans_trombone_blast_group.position = Vector3(0.0, off_y + 0.22, off_x * 0.65)
			_sans_trombone_blast_group.rotation = Vector3(0.0, PI, sin(elapsed * 35.0) * 0.12)
			var p: float = clampf(0.65 + elapsed * 11.0, 0.65, 1.35)
			_sans_trombone_blast_group.scale = Vector3(p, p, p * 1.15)
		"sans_ceiling_bone_rain":
			_sans_ceiling_bone_rain_group.visible = true
			_sans_ceiling_bone_rain_group.position = Vector3(0.0, off_y * 0.85, off_x * 0.5)
			_sans_ceiling_bone_rain_group.rotation = Vector3(0.0, 0.0, sin(elapsed * 22.0) * 0.18)
			var p: float = clampf(0.6 + elapsed * 14.0, 0.6, 1.25)
			_sans_ceiling_bone_rain_group.scale = Vector3(p * rad, p * rad, p * rad)
		"sans_karma_scythe":
			_sans_karma_scythe_group.visible = true
			_sans_karma_scythe_group.position = Vector3(0.0, off_y * 0.78, off_x * 0.70)
			_sans_karma_scythe_group.rotation = Vector3(0.0, elapsed * 14.0, sin(elapsed * 28.0) * 0.2)
			var p: float = 0.95 + sin(elapsed * 42.0) * 0.14
			_sans_karma_scythe_group.scale = Vector3(p * rad, p * 1.25, p * rad)
		"sans_blaster_rune_halo":
			_sans_blaster_rune_halo_group.visible = true
			_sans_blaster_rune_halo_group.position = Vector3(0.0, off_y + 0.1, 0.55)
			_sans_blaster_rune_halo_group.rotation = Vector3(0.0, 0.0, elapsed * 10.0)
			var p: float = clampf(0.55 + elapsed * 12.0, 0.55, 1.15)
			_sans_blaster_rune_halo_group.scale = Vector3(p, p, p)
		"sans_bone_portal_rift":
			_sans_bone_portal_rift_group.visible = true
			_sans_bone_portal_rift_group.position = Vector3(0.0, off_y, off_x * 0.9)
			_sans_bone_portal_rift_group.rotation = Vector3(0.0, 0.0, sin(elapsed * 24.0) * 0.15)
			var p: float = clampf(0.5 + elapsed * 16.0, 0.5, 1.2)
			_sans_bone_portal_rift_group.scale = Vector3(p, p * 1.35, p)
		"sans_shortcut_glitch":
			_sans_shortcut_glitch_group.visible = true
			_sans_shortcut_glitch_group.position = Vector3(0.0, 0.1, 0.0)
			_sans_shortcut_glitch_group.rotation = Vector3(elapsed * 18.0, elapsed * 26.0, elapsed * 20.0)
			var p: float = 0.70 + sin(elapsed * 65.0) * 0.30
			_sans_shortcut_glitch_group.scale = Vector3(p, p * 1.4, p)
		"sans_blue_soul_cage":
			_sans_blue_soul_cage_group.visible = true
			_sans_blue_soul_cage_group.position = Vector3(0.0, off_y + 0.15, 0.0)
			_sans_blue_soul_cage_group.rotation = Vector3(0.0, 0.0, sin(elapsed * 18.0) * 0.08)
			var p: float = clampf(0.65 + elapsed * 8.0, 0.65, 1.35) * rad
			_sans_blue_soul_cage_group.scale = Vector3(p, p, p)
		"mm_buster_muzzle":
			_mm_buster_muzzle_group.visible = true
			_mm_buster_muzzle_group.position = Vector3(0.0, 0.25, 0.65)
			_mm_buster_muzzle_group.scale = Vector3.ONE * (0.85 + sin(elapsed * 45.0) * 0.2)
		"mm_flame_sword":
			_mm_flame_sword_group.visible = true
			_mm_flame_sword_group.position = Vector3(0.0, off_y, off_x * 0.85)
			_mm_flame_sword_group.rotation = Vector3(0.0, PI * 0.5, -0.4 - elapsed * 14.0)
		"mm_slash_claw":
			_mm_slash_claw_group.visible = true
			_mm_slash_claw_group.position = Vector3(0.0, off_y, off_x * 0.85)
			_mm_slash_claw_group.rotation = Vector3(0.0, PI * 0.5, elapsed * 14.0)
		"mm_air_shooter":
			_mm_air_shooter_group.visible = true
			_mm_air_shooter_group.position = Vector3(0.0, off_y + 0.35, 0.0)
			_mm_air_shooter_group.rotation = Vector3(0.0, elapsed * 24.0, 0.0)
		"mm_hard_knuckle":
			_mm_hard_knuckle_group.visible = true
			_mm_hard_knuckle_group.position = Vector3(0.0, off_y - elapsed * 1.4, 0.15)
		"mm_mega_upper":
			_mm_mega_upper_group.visible = true
			_mm_mega_upper_group.position = Vector3(0.0, off_y, 0.35)
		"mm_slide_dust":
			_mm_slide_dust_group.visible = true
			_mm_slide_dust_group.position = Vector3(0.0, -0.65, 0.25)
		_:
			_slash_arc_mesh.visible = true
			_set_mesh_color(_slash_arc_mesh, Color(0.98, 0.75, 0.14, 0.88) if active_attack.vfx_type == "slash_gold" else Color(0.22, 0.74, 0.97, 0.88))
			_slash_arc_mesh.position = Vector3(0.0, off_y, off_x * 0.75)
			_slash_arc_mesh.rotation = Vector3(0.0, PI * 0.5, deg_to_rad(active_attack.angle_degrees - 45.0) + elapsed * 8.0)
			_slash_arc_mesh.scale = Vector3.ONE * (rad * 1.15)
#endregion

#region Fábricas de Mallas Primitivas 3D
func _make_unshaded_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = col
	return m

func _set_mesh_color(mi: MeshInstance3D, col: Color) -> void:
	if mi and mi.material_override is StandardMaterial3D:
		(mi.material_override as StandardMaterial3D).albedo_color = col

func _create_torus_mesh(outer_r: float, thickness: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = maxf(0.01, outer_r - thickness)
	torus.outer_radius = outer_r + thickness
	mi.mesh = torus
	mi.rotation.x = PI * 0.5
	mi.material_override = _make_unshaded_mat(col)
	return mi

func _create_sphere_mesh(rad: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = rad
	sp.height = rad * 2.0
	mi.mesh = sp
	mi.material_override = _make_unshaded_mat(col)
	return mi

func _create_cyl_mesh(top_r: float, bot_r: float, h: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_r
	cyl.bottom_radius = bot_r
	cyl.height = h
	mi.mesh = cyl
	mi.material_override = _make_unshaded_mat(col)
	return mi

func _create_beam_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_sphere_mesh(0.42, Color(0.95, 0.98, 1.0, 0.95)))
	var cyl := _create_cyl_mesh(0.28, 0.36, 2.6, Color(0.22, 0.74, 0.97, 0.88))
	cyl.rotation.z = -PI * 0.5
	cyl.position.x = 1.35
	grp.add_child(cyl)
	return grp

func _create_bone_pillar_group() -> Node3D:
	var grp := Node3D.new()
	var col := Color(0.95, 0.98, 1.0, 0.95)
	for i in [-1, 0, 1]:
		var single := Node3D.new()
		single.add_child(_create_cyl_mesh(0.06, 0.06, 0.85, col))
		var knob_l := _create_sphere_mesh(0.09, col)
		knob_l.position = Vector3(-0.05, 0.42, 0.0)
		var knob_r := _create_sphere_mesh(0.09, col)
		knob_r.position = Vector3(0.05, 0.42, 0.0)
		single.add_child(knob_l)
		single.add_child(knob_r)
		single.position = Vector3(float(i) * 0.26, 0.35, 0.0)
		single.rotation.z = float(i) * -0.15
		grp.add_child(single)
	return grp

func _create_spiral_vortex_group() -> Node3D:
	var grp := Node3D.new()
	var z_list := [-0.58, 0.0, 0.58]
	var r_list := [0.56, 0.68, 0.52]
	for i in range(3):
		var ring := _create_torus_mesh(r_list[i], 0.028, Color(0.97, 0.98, 1.0, 0.82) if i == 1 else Color(0.99, 0.90, 0.54, 0.65))
		ring.position = Vector3(0.0, 0.0, z_list[i])
		grp.add_child(ring)
	return grp

func _create_ki_knee_cone_group() -> Node3D:
	var grp := Node3D.new()
	var outer_cone := _create_cyl_mesh(0.02, 0.62, 1.65, Color(0.22, 0.74, 0.97, 0.52))
	outer_cone.rotation.x = PI * 0.5
	grp.add_child(outer_cone)
	var inner_cone := _create_cyl_mesh(0.01, 0.38, 1.45, Color(0.88, 0.95, 1.0, 0.78))
	inner_cone.rotation.x = PI * 0.5
	inner_cone.position.z = 0.12
	grp.add_child(inner_cone)
	var ring := _create_torus_mesh(0.46, 0.032, Color(0.49, 0.83, 0.99, 0.88))
	ring.position.z = 0.35
	grp.add_child(ring)
	return grp

func _create_somersault_vortex_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_torus_mesh(0.96, 0.068, Color(0.15, 0.39, 0.92, 0.88)))
	var b2 := _create_torus_mesh(0.92, 0.052, Color(0.22, 0.74, 0.97, 0.84))
	b2.position.z = 0.04
	grp.add_child(b2)
	var w1 := _create_torus_mesh(0.76, 0.024, Color(0.97, 0.98, 1.0, 0.82))
	w1.position.z = -0.05
	grp.add_child(w1)
	return grp

func _create_elbow_slash_beam_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_cyl_mesh(0.22, 0.28, 2.45, Color(0.15, 0.39, 0.92, 0.72)))
	grp.add_child(_create_cyl_mesh(0.13, 0.18, 2.52, Color(0.22, 0.74, 0.97, 0.88)))
	grp.add_child(_create_cyl_mesh(0.06, 0.09, 2.58, Color(1.0, 1.0, 1.0, 0.98)))
	var flash := _create_sphere_mesh(0.28, Color(1.0, 1.0, 1.0, 0.95))
	flash.position = Vector3(0.0, 1.15, 0.0)
	grp.add_child(flash)
	return grp

func _create_kick_crescent_arc_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_torus_mesh(1.32, 0.14, Color(0.11, 0.31, 0.85, 0.82)))
	var mid := _create_torus_mesh(1.30, 0.09, Color(0.22, 0.74, 0.97, 0.90))
	mid.position.z = 0.02
	grp.add_child(mid)
	var core := _create_torus_mesh(1.28, 0.045, Color(1.0, 1.0, 1.0, 0.96))
	core.position.z = 0.04
	grp.add_child(core)
	return grp

func _create_divekick_vfx_group() -> Node3D:
	var grp := Node3D.new()
	var outer_cone := _create_cyl_mesh(0.02, 0.52, 2.35, Color(0.22, 0.74, 0.97, 0.65))
	outer_cone.rotation.x = PI * 0.5
	grp.add_child(outer_cone)
	var inner_cone := _create_cyl_mesh(0.01, 0.32, 2.15, Color(1.0, 1.0, 1.0, 0.92))
	inner_cone.rotation.x = PI * 0.5
	inner_cone.position.z = 0.15
	grp.add_child(inner_cone)
	var tip_ring := _create_torus_mesh(0.48, 0.038, Color(0.49, 0.83, 0.99, 0.92))
	tip_ring.position.z = 1.12
	grp.add_child(tip_ring)
	return grp

func _create_silk_thrust_starburst_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_sphere_mesh(0.22, Color(1.0, 1.0, 1.0, 0.98)))
	grp.add_child(_create_torus_mesh(0.48, 0.022, Color(1.0, 1.0, 1.0, 0.85)))
	var angles := [-60.0, -45.0, -30.0, -15.0, 0.0, 15.0, 30.0, 45.0, 60.0, 180.0]
	var lengths := [0.85, 1.15, 1.35, 1.45, 1.55, 1.45, 1.35, 1.15, 0.85, 0.65]
	for i in range(angles.size()):
		var spike := _create_cyl_mesh(0.005, 0.045, lengths[i], Color(1.0, 1.0, 1.0, 0.95))
		var ang: float = deg_to_rad(angles[i])
		spike.position = Vector3(cos(ang) * (lengths[i] * 0.45), sin(ang) * (lengths[i] * 0.45), 0.0)
		spike.rotation.z = ang - PI * 0.5
		grp.add_child(spike)
	return grp

func _create_silk_buzzsaw_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_torus_mesh(1.05, 0.038, Color(1.0, 1.0, 1.0, 0.96)))
	grp.add_child(_create_torus_mesh(0.72, 0.025, Color(1.0, 1.0, 1.0, 0.88)))
	grp.add_child(_create_sphere_mesh(0.24, Color(1.0, 1.0, 1.0, 0.98)))
	for i in range(8):
		var blade := _create_cyl_mesh(0.01, 0.05, 1.0, Color(1.0, 1.0, 1.0, 0.92))
		blade.rotation.z = float(i) * (PI * 0.25)
		grp.add_child(blade)
	return grp

func _create_silk_dair_drill_group() -> Node3D:
	var grp := Node3D.new()
	# Cono afilado apuntando hacia +X para que rotation.z = -0.30*PI apunte hacia abajo-adelante (+X, -Y)
	var cone_out := _create_cyl_mesh(0.02, 0.56, 2.05, Color(1.0, 1.0, 1.0, 0.78))
	cone_out.rotation.z = -PI * 0.5
	grp.add_child(cone_out)
	var cone_in := _create_cyl_mesh(0.01, 0.34, 1.90, Color(0.96, 0.25, 0.32, 0.88))
	cone_in.rotation.z = -PI * 0.5
	grp.add_child(cone_in)
	var ring1 := _create_torus_mesh(0.46, 0.026, Color(1.0, 1.0, 1.0, 0.92))
	ring1.position.x = -0.35
	ring1.rotation = Vector3(0.0, 0.0, PI * 0.5)
	grp.add_child(ring1)
	var ring2 := _create_torus_mesh(0.32, 0.022, Color(1.0, 1.0, 1.0, 0.86))
	ring2.position.x = 0.25
	ring2.rotation = Vector3(0.0, 0.0, PI * 0.5)
	grp.add_child(ring2)
	return grp

func _create_silk_spear_beam_group() -> Node3D:
	var grp := Node3D.new()
	# Lanza de Seda calibrada exactamente al alcance de la hitbox (2.8m) con núcleo blanco y halo carmesí
	var beam := _create_cyl_mesh(0.025, 0.055, 2.8, Color(1.0, 1.0, 1.0, 0.98))
	beam.rotation.z = -PI * 0.5
	beam.position.x = 1.4
	grp.add_child(beam)
	var glow := _create_cyl_mesh(0.055, 0.11, 2.65, Color(0.95, 0.25, 0.34, 0.45))
	glow.rotation.z = -PI * 0.5
	glow.position.x = 1.35
	grp.add_child(glow)
	var impact_burst := _create_sphere_mesh(0.24, Color(1.0, 1.0, 1.0, 0.98))
	impact_burst.position.x = 2.75
	grp.add_child(impact_burst)
	var ring := _create_torus_mesh(0.34, 0.024, Color(1.0, 1.0, 1.0, 0.88))
	ring.position.x = 0.45
	ring.rotation = Vector3(0.0, 0.0, PI * 0.5)
	grp.add_child(ring)
	return grp

func _create_silk_dome_eruption_group() -> Node3D:
	var grp := Node3D.new()
	# Anillo de choque paralelo al suelo (TorusMesh nace horizontal en XZ)
	var shock_ring := _create_torus_mesh(1.45, 0.045, Color(1.0, 1.0, 1.0, 0.90))
	shock_ring.rotation.x = 0.0
	grp.add_child(shock_ring)
	var spike_angles := [-75.0, -65.0, -55.0, -45.0, -35.0, -25.0, -15.0, -5.0, 5.0, 15.0, 25.0, 35.0, 45.0, 55.0, 65.0, 75.0]
	var heights := [1.2, 1.5, 1.7, 2.0, 2.2, 2.4, 2.5, 2.6, 2.6, 2.5, 2.4, 2.2, 2.0, 1.7, 1.5, 1.2]
	for i in range(spike_angles.size()):
		var h: float = heights[i]
		var ang: float = deg_to_rad(spike_angles[i])
		var spike := _create_cyl_mesh(0.008, 0.068, h, Color(1.0, 1.0, 1.0, 0.95))
		spike.position = Vector3(sin(ang) * (h * 0.45), cos(ang) * (h * 0.45), 0.0)
		spike.rotation.z = -ang
		grp.add_child(spike)
	return grp

func _create_silk_nair_surround_group() -> Node3D:
	var grp := Node3D.new()
	# 3 anillos de seda verdaderamente ortogonales (XY, XZ y YZ)
	grp.add_child(_create_torus_mesh(1.05, 0.032, Color(1.0, 1.0, 1.0, 0.92)))
	var r2 := _create_torus_mesh(0.98, 0.026, Color(1.0, 1.0, 1.0, 0.84))
	r2.rotation = Vector3(0.0, 0.0, 0.0)
	grp.add_child(r2)
	var r3 := _create_torus_mesh(0.92, 0.024, Color(0.96, 0.25, 0.34, 0.65))
	r3.rotation = Vector3(0.0, 0.0, PI * 0.5)
	grp.add_child(r3)
	return grp

func _create_silk_grapple_up_group() -> Node3D:
	var grp := Node3D.new()
	# Hilo tenso de Garra de Seda hacia arriba-adelante
	var thread := _create_cyl_mesh(0.018, 0.032, 3.0, Color(1.0, 1.0, 1.0, 0.96))
	thread.position = Vector3(0.45, 1.35, 0.0)
	thread.rotation.z = -0.30
	grp.add_child(thread)
	var tip := _create_sphere_mesh(0.18, Color(1.0, 1.0, 1.0, 0.98))
	tip.position = Vector3(0.88, 2.75, 0.0)
	grp.add_child(tip)
	var ring := _create_torus_mesh(0.55, 0.028, Color(0.96, 0.25, 0.34, 0.78))
	ring.position = Vector3(0.35, 1.05, 0.0)
	ring.rotation = Vector3(0.15, 0.0, -0.30)
	grp.add_child(ring)
	return grp

func _create_silk_gossamer_storm_group() -> Node3D:
	var grp := Node3D.new()
	# Jaula esférica de hilos cruzados estilo Tormenta de Seda ("¡SHAW!") de Hollow Knight / Silksong
	var core_glow := _create_sphere_mesh(0.75, Color(1.0, 0.95, 0.96, 0.32))
	grp.add_child(core_glow)
	var ring_configs := [
		[1.52, 0.036, Vector3(PI * 0.5, 0.0, 0.0), Color(1.0, 1.0, 1.0, 0.96)],
		[1.46, 0.030, Vector3(0.0, 0.0, 0.0), Color(1.0, 1.0, 1.0, 0.92)],
		[1.42, 0.028, Vector3(0.0, 0.0, PI * 0.5), Color(1.0, 1.0, 1.0, 0.90)],
		[1.35, 0.026, Vector3(0.75, 0.65, 0.45), Color(1.0, 1.0, 1.0, 0.88)],
		[1.30, 0.024, Vector3(-0.75, 0.55, -0.55), Color(0.96, 0.24, 0.32, 0.75)],
		[1.15, 0.022, Vector3(0.45, -0.85, 0.70), Color(1.0, 1.0, 1.0, 0.85)]
	]
	for rc in ring_configs:
		var r := _create_torus_mesh(rc[0], rc[1], rc[3])
		r.rotation = rc[2]
		grp.add_child(r)
	for i in range(6):
		var slash := _create_cyl_mesh(0.012, 0.028, 2.9, Color(1.0, 1.0, 1.0, 0.86))
		slash.rotation = Vector3(float(i) * 0.52, float(i) * 0.38, float(i) * 0.78)
		grp.add_child(slash)
	return grp

#region Efectos Visuales Exclusivos de Freddy Fazbear SSJ3 (FNAF + Saiyajin)
func _create_freddy_claw_slash_group() -> Node3D:
	var grp := Node3D.new()
	# Triple garra metálica de endoesqueleto animatrónico con chispas eléctricas doradas
	var c1 := _create_torus_mesh(0.72, 0.045, Color(1.0, 0.68, 0.12, 0.95))
	c1.position = Vector3(0.0, 0.12, 0.08)
	c1.rotation = Vector3(0.0, 0.0, 0.15)
	grp.add_child(c1)

	var c2 := _create_torus_mesh(0.62, 0.042, Color(1.0, 0.92, 0.45, 1.0))
	c2.position = Vector3(0.0, 0.0, 0.0)
	grp.add_child(c2)

	var c3 := _create_torus_mesh(0.52, 0.038, Color(0.85, 0.48, 0.10, 0.90))
	c3.position = Vector3(0.0, -0.12, -0.08)
	c3.rotation = Vector3(0.0, 0.0, -0.15)
	grp.add_child(c3)

	# Chispas de interferencia y glitch animatrónico
	var angles: Array[float] = [0.35, -0.25, 0.65, -0.55]
	for ang in angles:
		var spark := _create_cyl_mesh(0.008, 0.016, 0.55, Color(1.0, 0.98, 0.65, 0.95))
		spark.rotation = Vector3(ang * 0.5, 0.0, ang)
		spark.position = Vector3(0.15 * ang, 0.25 * ang, 0.0)
		grp.add_child(spark)
	return grp

func _create_freddy_mic_shockwave_group() -> Node3D:
	var grp := Node3D.new()
	# Onda sónica expansiva con impacto de micrófono dorado
	var ring_out := _create_torus_mesh(0.68, 0.05, Color(1.0, 0.82, 0.18, 0.90))
	grp.add_child(ring_out)

	var ring_in := _create_torus_mesh(0.42, 0.03, Color(1.0, 0.95, 0.6, 0.95))
	ring_in.position.z = 0.06
	grp.add_child(ring_in)

	var flash := _create_sphere_mesh(0.24, Color(1.0, 0.92, 0.5, 0.95))
	flash.position.z = 0.08
	grp.add_child(flash)

	for i in range(4):
		var spoke := _create_cyl_mesh(0.01, 0.01, 0.72, Color(1.0, 0.75, 0.2, 0.85))
		spoke.rotation.z = float(i) * (PI * 0.25)
		grp.add_child(spoke)
	return grp

func _create_freddy_scooper_group() -> Node3D:
	var grp := Node3D.new()
	# Cuchara mecánica industrial (The Scooper) barriendo el suelo con chispas metálicas
	var scoop_main := _create_torus_mesh(0.92, 0.08, Color(0.95, 0.55, 0.10, 0.95))
	grp.add_child(scoop_main)

	var scoop_edge := _create_torus_mesh(0.82, 0.05, Color(1.0, 0.85, 0.35, 1.0))
	scoop_edge.position.y = 0.04
	grp.add_child(scoop_edge)

	# Dientes mecánicos del Scooper
	for i in [-0.35, 0.0, 0.35]:
		var tooth := _create_cyl_mesh(0.025, 0.045, 0.38, Color(0.9, 0.45, 0.1, 0.95))
		tooth.position = Vector3(float(i) * 0.75, -0.15, 0.0)
		tooth.rotation.z = float(i) * 0.8
		grp.add_child(tooth)

	var spark_flash := _create_sphere_mesh(0.32, Color(1.0, 0.75, 0.2, 0.9))
	spark_flash.position = Vector3(0.0, -0.2, 0.0)
	grp.add_child(spark_flash)
	return grp

func _create_freddy_plummet_group() -> Node3D:
	var grp := Node3D.new()
	# Caída pesada de pistón animatrónico con explosión hidráulica vertical
	var outer_blast := _create_cyl_mesh(0.22, 0.38, 2.4, Color(1.0, 0.72, 0.12, 0.85))
	grp.add_child(outer_blast)

	var inner_core := _create_cyl_mesh(0.12, 0.18, 2.5, Color(1.0, 0.95, 0.6, 0.98))
	grp.add_child(inner_core)

	var ground_ring := _create_torus_mesh(0.88, 0.07, Color(1.0, 0.82, 0.2, 0.95))
	ground_ring.position.y = -1.15
	grp.add_child(ground_ring)

	for i in range(4):
		var ground_spark := _create_cyl_mesh(0.012, 0.02, 0.75, Color(1.0, 0.92, 0.55, 0.9))
		ground_spark.position = Vector3(0.0, -1.15, 0.0)
		ground_spark.rotation = Vector3(0.0, float(i) * (PI * 0.5), PI * 0.5)
		grp.add_child(ground_spark)
	return grp

func _create_freddy_hat_pop_group() -> Node3D:
	var grp := Node3D.new()
	# Expulsión vertical de resorte y sombrero con estallido de energía dorada
	var streak := _create_cyl_mesh(0.03, 0.32, 1.75, Color(1.0, 0.85, 0.25, 0.92))
	grp.add_child(streak)

	# Espiras de resorte metálico
	for y_off in [-0.35, -0.05, 0.25]:
		var spring_ring := _create_torus_mesh(0.25, 0.025, Color(1.0, 0.75, 0.15, 0.95))
		spring_ring.position.y = y_off
		grp.add_child(spring_ring)

	var burst_orb := _create_sphere_mesh(0.32, Color(1.0, 0.95, 0.7, 0.98))
	burst_orb.position.y = 0.85
	grp.add_child(burst_orb)
	return grp

func _create_freddy_sonic_screech_group() -> Node3D:
	var grp := Node3D.new()
	# Grito sónico de caja de voz de Chica/FNAF en cono ascendente
	var r1 := _create_torus_mesh(0.32, 0.025, Color(1.0, 0.95, 0.6, 0.95))
	r1.position.z = 0.0
	grp.add_child(r1)

	var r2 := _create_torus_mesh(0.64, 0.035, Color(1.0, 0.80, 0.2, 0.88))
	r2.position.z = 0.28
	grp.add_child(r2)

	var r3 := _create_torus_mesh(0.98, 0.045, Color(0.90, 0.60, 0.12, 0.80))
	r3.position.z = 0.62
	grp.add_child(r3)

	for i in range(4):
		var wave_line := _create_cyl_mesh(0.008, 0.015, 1.25, Color(1.0, 0.98, 0.75, 0.85))
		wave_line.rotation = Vector3(PI * 0.5, float(i) * (PI * 0.5), 0.0)
		wave_line.position.z = 0.35
		grp.add_child(wave_line)
	return grp
#endregion

#region Efectos Visuales Exclusivos de Sans (Undertale — 15 Efectos Únicos)
func _setup_sans_bad_time_eye(humanoid: Node3D, character: Node) -> void:
	var is_sans_char: bool = character.has_method("is_sans") and character.is_sans()
	if not is_sans_char:
		return
	var skel: Skeleton3D = humanoid.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return
	var bone_name := "MagicEye_08"
	if skel.find_bone(bone_name) == -1:
		bone_name = "Eye.L_07"
	if skel.find_bone(bone_name) == -1:
		return
	_sans_bad_time_eye_attach = BoneAttachment3D.new()
	_sans_bad_time_eye_attach.bone_name = bone_name
	skel.add_child(_sans_bad_time_eye_attach)
	# Como Sans_Root tiene scale 100 y ModelRoot ~0.00038 (escala neta ~0.038), compensamos tamaño en hueso
	_sans_bad_time_eye_orb = _create_sphere_mesh(3.2, Color(0.10, 0.90, 1.0, 0.95))
	_sans_bad_time_eye_orb.visible = false
	_sans_bad_time_eye_attach.add_child(_sans_bad_time_eye_orb)

func _create_bone_prop(length: float, radius: float, col: Color) -> Node3D:
	var bone := Node3D.new()
	var shaft := _create_cyl_mesh(radius, radius, length, col)
	bone.add_child(shaft)
	var half_l: float = length * 0.5
	var knob_r: float = radius * 1.55
	for end_y in [-half_l, half_l]:
		for side_x in [-knob_r * 0.72, knob_r * 0.72]:
			var knob := _create_sphere_mesh(knob_r, col)
			knob.position = Vector3(side_x, end_y, 0.0)
			bone.add_child(knob)
	return bone

func _create_box_mesh(size: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = _make_unshaded_mat(col)
	return mi

func _create_sans_snap_spark_group() -> Node3D:
	var grp := Node3D.new()
	var core := _create_sphere_mesh(0.14, Color(0.85, 0.98, 1.0, 0.98))
	grp.add_child(core)
	for rot_z in [0.0, PI * 0.5, PI * 0.25, -PI * 0.25]:
		var ray := _create_box_mesh(Vector3(0.05, 0.62, 0.05), Color(0.20, 0.85, 1.0, 0.95))
		ray.rotation.z = rot_z
		grp.add_child(ray)
	grp.add_child(_create_torus_mesh(0.32, 0.02, Color(0.35, 0.92, 1.0, 0.85)))
	return grp

func _create_sans_twin_bones_group() -> Node3D:
	var grp := Node3D.new()
	# Base en y=0 para escalar verticalmente desde el piso hasta la altura exacta del rival
	for i in range(-2, 3):
		var col := Color(0.20, 0.85, 1.0, 0.98) if (abs(i) == 1) else Color(0.98, 0.99, 1.0, 0.98)
		var b := _create_bone_prop(1.0, 0.062, col)
		b.position = Vector3(float(i) * 0.14, 0.50, float(abs(i)) * 0.08)
		grp.add_child(b)
	var base_ring := _create_torus_mesh(0.55, 0.04, Color(0.22, 0.82, 1.0, 0.90))
	base_ring.rotation.x = PI * 0.5
	base_ring.position.y = 0.04
	grp.add_child(base_ring)
	return grp

func _create_sans_bone_gatling_group() -> Node3D:
	var grp := Node3D.new()
	for i in range(5):
		var fi: float = float(i - 2)
		var col := Color(0.20, 0.82, 1.0, 0.95) if (i % 2 == 1) else Color(1.0, 1.0, 1.0, 0.96)
		var b := _create_bone_prop(0.75, 0.028, col)
		b.rotation.x = PI * 0.5
		b.position = Vector3(fi * 0.16, sin(fi * 1.4) * 0.16, absf(fi) * -0.10 + 0.35)
		grp.add_child(b)
	return grp

func _create_sans_giant_bone_bat_group() -> Node3D:
	var grp := Node3D.new()
	var big_bone := _create_bone_prop(1.45, 0.072, Color(0.98, 0.99, 1.0, 0.98))
	big_bone.rotation.x = PI * 0.5
	big_bone.position = Vector3(0.0, 0.0, 0.72)
	grp.add_child(big_bone)
	var trail := _create_torus_mesh(0.85, 0.045, Color(0.22, 0.85, 1.0, 0.72))
	trail.rotation = Vector3(0.0, 0.0, 0.0)
	grp.add_child(trail)
	return grp

func _create_sans_floor_bone_ambush_group() -> Node3D:
	var grp := Node3D.new()
	# Franja de advertencia roja clásica de Undertale [!] en el piso + columnas de huesos verticales
	var warn_plate := _create_box_mesh(Vector3(0.75, 0.04, 1.35), Color(1.0, 0.12, 0.12, 0.78))
	warn_plate.position = Vector3(0.0, 0.02, 0.0)
	grp.add_child(warn_plate)
	for i in range(4):
		var b := _create_bone_prop(1.55, 0.045, Color(0.98, 0.98, 1.0, 0.96))
		b.position = Vector3(sin(float(i) * 2.1) * 0.12, 0.78, -0.45 + float(i) * 0.32)
		grp.add_child(b)
	return grp

func _create_sans_blue_stop_wave_group() -> Node3D:
	var grp := Node3D.new()
	var blue_col := Color(0.08, 0.78, 1.0, 0.96)
	var ground_ring := _create_torus_mesh(0.72, 0.04, blue_col)
	ground_ring.rotation.x = PI * 0.5
	grp.add_child(ground_ring)
	for i in range(-1, 2):
		var b := _create_bone_prop(0.68, 0.04, blue_col)
		b.position = Vector3(float(i) * 0.22, 0.34, 0.12)
		grp.add_child(b)
	return grp

func _create_sans_bone_carousel_group() -> Node3D:
	var grp := Node3D.new()
	var orbit_ring := _create_torus_mesh(0.92, 0.022, Color(0.25, 0.85, 1.0, 0.78))
	orbit_ring.rotation.x = PI * 0.5
	grp.add_child(orbit_ring)
	for i in range(8):
		var ang: float = float(i) * (TAU / 8.0)
		var col := Color(0.22, 0.84, 1.0, 0.95) if (i % 2 == 0) else Color(1.0, 1.0, 1.0, 0.96)
		var b := _create_bone_prop(0.62, 0.028, col)
		b.position = Vector3(cos(ang) * 0.92, 0.0, sin(ang) * 0.92)
		b.rotation.z = ang
		grp.add_child(b)
	return grp

func _create_sans_bone_jaw_crusher_group() -> Node3D:
	var grp := Node3D.new()
	# Doble hilera (techo y piso) de huesos mordiéndose como el pasillo óseo de Undertale
	for side_y in [-0.45, 0.45]:
		for i in range(-1, 2):
			var b := _create_bone_prop(0.55, 0.032, Color(0.96, 0.98, 1.0, 0.96))
			b.position = Vector3(float(i) * 0.22, side_y, float(i) * 0.14)
			grp.add_child(b)
	return grp

func _create_sans_trombone_blast_group() -> Node3D:
	var grp := Node3D.new()
	var brass := Color(1.0, 0.84, 0.18, 0.98)
	# Cuerpo del trombón dorado + campana
	var tube := _create_cyl_mesh(0.032, 0.032, 0.85, brass)
	tube.rotation.x = PI * 0.5
	tube.position = Vector3(0.0, 0.0, 0.25)
	grp.add_child(tube)
	var bell := _create_cyl_mesh(0.18, 0.038, 0.26, brass)
	bell.rotation.x = PI * 0.5
	bell.position = Vector3(0.0, 0.0, 0.72)
	grp.add_child(bell)
	# Ondas sónicas "Wah-Wah-Waaah"
	for k in range(3):
		var r := _create_torus_mesh(0.28 + float(k) * 0.26, 0.03, Color(1.0, 0.76 - float(k) * 0.12, 0.18, 0.88 - float(k) * 0.15))
		r.position.z = 0.88 + float(k) * 0.28
		grp.add_child(r)
	return grp

func _create_sans_ceiling_bone_rain_group() -> Node3D:
	var grp := Node3D.new()
	for i in range(-2, 3):
		var fan_a: float = float(i) * 0.34
		var b := _create_bone_prop(0.92, 0.032, Color(1.0, 1.0, 1.0, 0.96))
		b.rotation.z = -fan_a
		b.position = Vector3(sin(fan_a) * 0.35, cos(fan_a) * 0.22, 0.0)
		grp.add_child(b)
	grp.add_child(_create_torus_mesh(0.62, 0.025, Color(0.25, 0.85, 1.0, 0.75)))
	return grp

func _create_sans_karma_scythe_group() -> Node3D:
	var grp := Node3D.new()
	var karma_col := Color(0.76, 0.14, 1.0, 0.96)
	var spike := _create_cyl_mesh(0.015, 0.20, 1.40, karma_col)
	spike.rotation.x = PI
	grp.add_child(spike)
	var arc := _create_torus_mesh(0.65, 0.06, Color(0.90, 0.38, 1.0, 0.90))
	arc.rotation.y = PI * 0.5
	grp.add_child(arc)
	var ring := _create_torus_mesh(0.48, 0.03, Color(0.45, 0.05, 0.65, 0.88))
	ring.rotation.x = PI * 0.5
	grp.add_child(ring)
	return grp

func _create_sans_blaster_rune_halo_group() -> Node3D:
	var grp := Node3D.new()
	var cyan := Color(0.18, 0.88, 1.0, 0.92)
	grp.add_child(_create_torus_mesh(0.42, 0.025, cyan))
	var sq := _create_box_mesh(Vector3(0.48, 0.48, 0.03), Color(0.35, 0.95, 1.0, 0.45))
	grp.add_child(sq)
	return grp

func _create_sans_bone_portal_rift_group() -> Node3D:
	var grp := Node3D.new()
	# Marco rectangular blanco de combate Undertale + grieta azul
	var cyan := Color(0.15, 0.82, 1.0, 0.92)
	var white := Color(1.0, 1.0, 1.0, 0.95)
	for sy in [-0.45, 0.45]:
		var hbar := _create_box_mesh(Vector3(0.65, 0.04, 0.04), white)
		hbar.position.y = sy
		grp.add_child(hbar)
	for sx in [-0.32, 0.32]:
		var vbar := _create_box_mesh(Vector3(0.04, 0.90, 0.04), white)
		vbar.position.x = sx
		grp.add_child(vbar)
	grp.add_child(_create_torus_mesh(0.34, 0.03, cyan))
	return grp

func _create_sans_shortcut_glitch_group() -> Node3D:
	var grp := Node3D.new()
	for i in range(4):
		var col := Color(0.15, 0.88, 1.0, 0.88) if (i % 2 == 0) else Color(1.0, 1.0, 1.0, 0.92)
		var d := _create_box_mesh(Vector3(0.75 - float(i) * 0.12, 0.08, 0.75 - float(i) * 0.12), col)
		d.position.y = -0.3 + float(i) * 0.35
		d.rotation.y = float(i) * 0.7
		grp.add_child(d)
	return grp

func _create_sans_blue_soul_cage_group() -> Node3D:
	var grp := Node3D.new()
	var white := Color(1.0, 1.0, 1.0, 0.95)
	var soul_blue := Color(0.06, 0.42, 1.0, 0.98)
	# Caja de combate blanca de Undertale [ ]
	for s in [-0.72, 0.72]:
		var top_bot := _create_box_mesh(Vector3(1.48, 0.045, 0.045), white)
		top_bot.position.y = s
		grp.add_child(top_bot)
		var sides := _create_box_mesh(Vector3(0.045, 1.48, 0.045), white)
		sides.position.x = s
		grp.add_child(sides)
	# Corazón del Alma Azul 3D (dos lóbulos + punta inferior)
	var lobe_l := _create_sphere_mesh(0.20, soul_blue)
	lobe_l.position = Vector3(-0.14, 0.10, 0.0)
	grp.add_child(lobe_l)
	var lobe_r := _create_sphere_mesh(0.20, soul_blue)
	lobe_r.position = Vector3(0.14, 0.10, 0.0)
	grp.add_child(lobe_r)
	var tip := _create_cyl_mesh(0.29, 0.01, 0.38, soul_blue)
	tip.position = Vector3(0.0, -0.14, 0.0)
	grp.add_child(tip)
	# Anillo gravitacional descendente
	var shock := _create_torus_mesh(0.95, 0.04, Color(0.20, 0.75, 1.0, 0.85))
	shock.rotation.x = PI * 0.5
	shock.position.y = -0.45
	grp.add_child(shock)
	return grp

func _create_mm_leaf_shield_group() -> Node3D:
	var grp := Node3D.new()
	var leaf_col := Color(0.22, 0.92, 0.38, 0.94)
	for i in range(4):
		var ang: float = float(i) * (PI * 0.5)
		var leaf := _create_box_mesh(Vector3(0.22, 0.38, 0.08), leaf_col)
		leaf.position = Vector3(cos(ang) * 0.92, 0.0, sin(ang) * 0.92)
		leaf.rotation.y = -ang
		grp.add_child(leaf)
	return grp

func _create_mm_buster_muzzle_group() -> Node3D:
	var grp := Node3D.new()
	grp.add_child(_create_sphere_mesh(0.22, Color(1.0, 0.92, 0.28, 0.95)))
	grp.add_child(_create_torus_mesh(0.36, 0.03, Color(0.22, 0.85, 1.0, 0.90)))
	return grp

func _create_mm_flame_sword_group() -> Node3D:
	var grp := Node3D.new()
	var blade := _create_box_mesh(Vector3(0.12, 1.45, 0.28), Color(1.0, 0.42, 0.08, 0.95))
	blade.position.y = 0.45
	grp.add_child(blade)
	grp.add_child(_create_torus_mesh(0.85, 0.05, Color(1.0, 0.72, 0.14, 0.88)))
	return grp

func _create_mm_slash_claw_group() -> Node3D:
	var grp := Node3D.new()
	for i in [-0.14, 0.0, 0.14]:
		var claw := _create_torus_mesh(0.76, 0.035, Color(0.45, 0.92, 1.0, 0.95))
		claw.position.y = i
		grp.add_child(claw)
	return grp

func _create_mm_air_shooter_group() -> Node3D:
	var grp := Node3D.new()
	for i in range(3):
		var ring := _create_torus_mesh(0.35 + float(i) * 0.22, 0.035, Color(0.75, 0.94, 1.0, 0.88))
		ring.rotation.x = PI * 0.5
		ring.position.y = float(i) * 0.35
		grp.add_child(ring)
	return grp

func _create_mm_hard_knuckle_group() -> Node3D:
	var grp := Node3D.new()
	var fist := _create_box_mesh(Vector3(0.55, 0.65, 0.55), Color(0.20, 0.65, 1.0, 0.95))
	grp.add_child(fist)
	grp.add_child(_create_torus_mesh(0.58, 0.04, Color(1.0, 0.85, 0.25, 0.90)))
	return grp

func _create_mm_mega_upper_group() -> Node3D:
	var grp := Node3D.new()
	var col := _create_cyl_mesh(0.10, 0.42, 1.85, Color(0.20, 0.88, 1.0, 0.90))
	grp.add_child(col)
	grp.add_child(_create_sphere_mesh(0.32, Color(1.0, 0.92, 0.30, 0.95)))
	return grp

func _create_mm_slide_dust_group() -> Node3D:
	var grp := Node3D.new()
	for i in range(3):
		var streak := _create_box_mesh(Vector3(0.18, 0.18, 0.75), Color(0.45, 0.88, 1.0, 0.85))
		streak.position = Vector3(float(i - 1) * 0.22, 0.0, -0.35)
		grp.add_child(streak)
	return grp
#endregion
#endregion

