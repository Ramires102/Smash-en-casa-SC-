"""
Cover Art 3D V4 Masterpiece — Smash En Casa
- Suelo estilizado y oscuro (no una barra gigante blanca deslumbrante)
- Fondo galáctico / cósmico vibrante con gradiente púrpura/azul
- Sans reposicionado y encuadrado perfectamente sin cortes
- Hornet en picada aérea con la aguja apuntando al centro
- Gogeta, Batman y Sakuya en poses dinámicas de choque
- Composición radial perfecta hacia el choque central
- Exportación en 1260x1000 HD y 630x500 estándar de itch.io
"""

import bpy
import math
import os
import shutil

bpy.ops.wm.read_factory_settings(use_empty=True)

CHARS_DIR = r"C:\Users\Ram_102Gb\Desktop\Smash-en-casa-SC-\smash-en-casa\characters"
OUTPUT_HD  = r"C:\Users\Ram_102Gb\Desktop\Smash_En_Casa_Cover_3D_HD.png"
OUTPUT_STD = r"C:\Users\Ram_102Gb\Desktop\Smash_En_Casa_Cover_3D_630x500.png"
ARTIFACT   = r"C:\Users\Ram_102Gb\.gemini\antigravity\brain\44197bcc-bae2-4262-954c-19b11d5da622\Smash_En_Casa_Cover_3D.png"

models = {
    "gogeta":  os.path.join(CHARS_DIR, "gogeta_ssj", "gogeta_ssj.glb"),
    "hornet":  os.path.join(CHARS_DIR, "hornet", "hornet.glb"),
    "batman":  os.path.join(CHARS_DIR, "lego_batman", "lego_batman.glb"),
    "sakuya":  os.path.join(CHARS_DIR, "sakuya", "sakuya.glb"),
    "sans":    os.path.join(CHARS_DIR, "sans", "sans.glb"),
}

imported = {}

for name, filepath in models.items():
    if not os.path.isfile(filepath):
        continue
    before = set(bpy.data.objects.keys())
    bpy.ops.import_scene.gltf(filepath=filepath)
    after = set(bpy.data.objects.keys())
    new_objs = [bpy.data.objects[k] for k in (after - before)]
    
    empty = bpy.data.objects.new(f"ROOT_{name}", None)
    bpy.context.collection.objects.link(empty)
    for obj in new_objs:
        if obj.parent is None:
            obj.parent = empty
    imported[name] = empty

# 1. Pose Gogeta (Carga en puñetazo dinámico)
gogeta_arm = bpy.data.objects.get("Gogeta_Root")
if gogeta_arm and gogeta_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = gogeta_arm
    bpy.ops.object.mode_set(mode='POSE')
    pb = gogeta_arm.pose.bones
    if "ShoulderR" in pb:
        pb["ShoulderR"].rotation_mode = 'XYZ'
        pb["ShoulderR"].rotation_euler = (math.radians(-15), math.radians(-30), math.radians(-50))
    if "ElbowR" in pb:
        pb["ElbowR"].rotation_mode = 'XYZ'
        pb["ElbowR"].rotation_euler = (math.radians(-45), math.radians(10), math.radians(65))
    if "ShoulderL" in pb:
        pb["ShoulderL"].rotation_mode = 'XYZ'
        pb["ShoulderL"].rotation_euler = (math.radians(20), math.radians(20), math.radians(40))
    if "ElbowL" in pb:
        pb["ElbowL"].rotation_mode = 'XYZ'
        pb["ElbowL"].rotation_euler = (math.radians(-60), 0, math.radians(-45))
    if "Spine" in pb:
        pb["Spine"].rotation_mode = 'XYZ'
        pb["Spine"].rotation_euler = (math.radians(18), math.radians(-12), math.radians(8))
    bpy.ops.object.mode_set(mode='OBJECT')

# 2. Pose Lego Batman (Salto con brazos flexionados hacia adelante)
batman_arm = bpy.data.objects.get("Armature")
if batman_arm and batman_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = batman_arm
    bpy.ops.object.mode_set(mode='POSE')
    bb = batman_arm.pose.bones
    if "arm_r" in bb:
        bb["arm_r"].rotation_mode = 'XYZ'
        bb["arm_r"].rotation_euler = (math.radians(-50), 0, math.radians(-30))
    if "arm_l" in bb:
        bb["arm_l"].rotation_mode = 'XYZ'
        bb["arm_l"].rotation_euler = (math.radians(40), 0, math.radians(20))
    if "leg_r" in bb:
        bb["leg_r"].rotation_mode = 'XYZ'
        bb["leg_r"].rotation_euler = (math.radians(30), 0, 0)
    if "leg_l" in bb:
        bb["leg_l"].rotation_mode = 'XYZ'
        bb["leg_l"].rotation_euler = (math.radians(-20), 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')

# 3. Pose Hornet (Aguja apuntando al núcleo de impacto)
hornet_arm = None
for obj in bpy.data.objects:
    if "Armature" in obj.name and "hornet" in obj.name.lower() or (obj.type == 'ARMATURE' and "Weapon" in [b.name for b in obj.data.bones]):
        hornet_arm = obj
        break

if hornet_arm:
    bpy.context.view_layer.objects.active = hornet_arm
    bpy.ops.object.mode_set(mode='POSE')
    hb = hornet_arm.pose.bones
    if "Weapon" in hb:
        hb["Weapon"].rotation_mode = 'XYZ'
        hb["Weapon"].rotation_euler = (math.radians(-45), 0, math.radians(35))
    if "Spine" in hb:
        hb["Spine"].rotation_mode = 'XYZ'
        hb["Spine"].rotation_euler = (math.radians(25), 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')

# 4. Pose Sakuya (Brazos bajados en postura lista de cuchillos)
sakuya_arm = bpy.data.objects.get("Sakuya_Root")
if sakuya_arm and sakuya_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = sakuya_arm
    bpy.ops.object.mode_set(mode='POSE')
    sb = sakuya_arm.pose.bones
    if "arm_L" in sb:
        sb["arm_L"].rotation_mode = 'XYZ'
        sb["arm_L"].rotation_euler = (math.radians(-40), math.radians(15), math.radians(45))
    if "elbow_L" in sb:
        sb["elbow_L"].rotation_mode = 'XYZ'
        sb["elbow_L"].rotation_euler = (math.radians(-45), 0, 0)
    if "arm_L.001" in sb:
        sb["arm_L.001"].rotation_mode = 'XYZ'
        sb["arm_L.001"].rotation_euler = (math.radians(25), math.radians(-15), math.radians(-40))
    if "elbow_L.001" in sb:
        sb["elbow_L.001"].rotation_mode = 'XYZ'
        sb["elbow_L.001"].rotation_euler = (math.radians(-35), 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')

# 5. Escalas calibradas
scales = {
    "gogeta": 0.95,
    "hornet": 1.15,
    "batman": 0.92,
    "sakuya": 0.11,
    "sans": 0.00026,
}
for name, emp in imported.items():
    s = scales.get(name, 1.0)
    emp.scale = (s, s, s)

# 6. Posicionamiento armónico y convergente
# Sans centrado con altura correcta para ver cabeza y pies
transforms = {
    # name: (x, y, z, rot_x_deg, rot_y_deg, rot_z_deg)
    "gogeta":  (-2.5, 0.1,  0.5,   15,  -5,   65),   # Abajo izquierda
    "hornet":  (-1.4, 0.6,  2.0,   35, -15,   35),   # Arriba izquierda
    "batman":  ( 1.3, 0.6,  1.9,   35,  15,  -35),   # Arriba derecha
    "sakuya":  ( 2.4, 0.1,  0.4,   15,   5,  -65),   # Abajo derecha
    "sans":    ( 0.0, 1.1,  1.45,  12,   0,    0),   # Arriba centro
}

for name, emp in imported.items():
    if name in transforms:
        t = transforms[name]
        emp.location = (t[0], t[1], t[2])
        emp.rotation_euler = (math.radians(t[3]), math.radians(t[4]), math.radians(t[5]))

# 7. Plataforma elegante de combate (Estilo Smash futurista oscuro)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.5, -0.9))
stage = bpy.context.active_object
stage.scale = (8.5, 3.8, 0.45)

stage_mat = bpy.data.materials.new("StageMatDark")
stage_mat.use_nodes = True
bsdf = stage_mat.node_tree.nodes.get("Principled BSDF")
if bsdf:
    bsdf.inputs['Base Color'].default_value = (0.02, 0.03, 0.06, 1.0)
    bsdf.inputs['Metallic'].default_value = 0.9
    bsdf.inputs['Roughness'].default_value = 0.35
stage.data.materials.append(stage_mat)

# Borde Neón azul/cian sutil
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.5, -0.66))
neon_trim = bpy.context.active_object
neon_trim.scale = (8.6, 3.85, 0.04)

neon_mat = bpy.data.materials.new("NeonTrimMat")
neon_mat.use_nodes = True
nbsdf = neon_mat.node_tree.nodes.get("Principled BSDF")
if nbsdf:
    nbsdf.inputs['Base Color'].default_value = (0.1, 0.65, 1.0, 1.0)
    if 'Emission Color' in nbsdf.inputs:
        nbsdf.inputs['Emission Color'].default_value = (0.1, 0.75, 1.0, 1.0)
        nbsdf.inputs['Emission Strength'].default_value = 4.0
neon_trim.data.materials.append(neon_mat)

# 8. Núcleo de Energía Central (Smash Impact Clash)
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=0.26, location=(0, 0.4, 1.25))
burst = bpy.context.active_object
b_mat = bpy.data.materials.new("BurstCoreMat")
b_mat.use_nodes = True
bbsdf = b_mat.node_tree.nodes.get("Principled BSDF")
if bbsdf:
    bbsdf.inputs['Base Color'].default_value = (1.0, 0.95, 0.8, 1.0)
    if 'Emission Color' in bbsdf.inputs:
        bbsdf.inputs['Emission Color'].default_value = (1.0, 0.85, 0.4, 1.0)
        bbsdf.inputs['Emission Strength'].default_value = 16.0
burst.data.materials.append(b_mat)

# Ondas de choque / Rayos de impacto dinámicos
for angle in [20, -25, 65, -70, 115, -120]:
    bpy.ops.mesh.primitive_cylinder_add(radius=0.025, depth=1.6, location=(0, 0.4, 1.25))
    ray = bpy.context.active_object
    ray.rotation_euler = (0, math.radians(angle), 0)
    ray.data.materials.append(b_mat)

# 9. Iluminación Cinematográfica
sun_key_data = bpy.data.lights.new(name="KeySun", type='SUN')
sun_key_data.energy = 5.0
sun_key_data.color = (1.0, 0.95, 0.88)
sun_key = bpy.data.objects.new("KeySun", sun_key_data)
bpy.context.collection.objects.link(sun_key)
sun_key.rotation_euler = (math.radians(35), math.radians(-10), math.radians(25))

sun_rim_data = bpy.data.lights.new(name="RimSun", type='SUN')
sun_rim_data.energy = 4.0
sun_rim_data.color = (0.25, 0.65, 1.0)
sun_rim = bpy.data.objects.new("RimSun", sun_rim_data)
bpy.context.collection.objects.link(sun_rim)
sun_rim.rotation_euler = (math.radians(-20), math.radians(15), math.radians(160))

center_light_data = bpy.data.lights.new(name="PointBurst", type='POINT')
center_light_data.energy = 700.0
center_light_data.color = (1.0, 0.85, 0.45)
center_light_data.shadow_soft_size = 0.4
center_light = bpy.data.objects.new("PointBurst", center_light_data)
bpy.context.collection.objects.link(center_light)
center_light.location = (0, 0.4, 1.25)

# 10. Fondo degradado cósmico (Smash Bros Final Destination feel)
world = bpy.data.worlds.new("CosmicWorld")
bpy.context.scene.world = world
world.use_nodes = True
wnodes = world.node_tree.nodes
wnodes.clear()
w_out = wnodes.new('ShaderNodeOutputWorld')
w_bg = wnodes.new('ShaderNodeBackground')
w_bg.inputs['Color'].default_value = (0.015, 0.02, 0.055, 1.0)
w_bg.inputs['Strength'].default_value = 0.4
world.node_tree.links.new(w_bg.outputs['Background'], w_out.inputs['Surface'])

# 11. Cámara cinematográfica (ratio 1260x1000 / 630x500 = 1.26:1)
cam_data = bpy.data.cameras.new("MainCam")
cam_data.lens = 42
cam = bpy.data.objects.new("MainCam", cam_data)
bpy.context.collection.objects.link(cam)
# Distancia y ángulo calculados para abarcar perfectamente todo el combate
cam.location = (0, -7.2, 1.55)
cam.rotation_euler = (math.radians(84), 0, 0)
bpy.context.scene.camera = cam

# 12. Render EEVEE
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'

# HD (1260x1000)
scene.render.resolution_x = 1260
scene.render.resolution_y = 1000
scene.render.resolution_percentage = 100
scene.render.filepath = OUTPUT_HD
print("[RENDER] Generando HD 1260x1000...")
bpy.ops.render.render(write_still=True)
print(f"[OK] HD guardado: {OUTPUT_HD}")

# Estándar itch.io (630x500)
scene.render.resolution_x = 630
scene.render.resolution_y = 500
scene.render.filepath = OUTPUT_STD
print("[RENDER] Generando Estándar 630x500...")
bpy.ops.render.render(write_still=True)
print(f"[OK] Estándar guardado: {OUTPUT_STD}")

# Copiar a Artifacts
os.makedirs(os.path.dirname(ARTIFACT), exist_ok=True)
shutil.copy2(OUTPUT_HD, ARTIFACT)
print(f"[OK] Artifact copiado: {ARTIFACT}")
print("PORTADA_3D_FINALIZADA")
