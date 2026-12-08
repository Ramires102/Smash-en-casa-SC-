"""
Cover Art 3D V3 Definitive — Smash En Casa
- Poses de combate auténticas (Gogeta, Batman, Sakuya, Hornet, Sans)
- Sans con encuadre completo de pies a cabeza
- Iluminación épica Smash Bros con resplandor, rim light y destello central
- Proporciones y distancias perfectamente calibradas para itch.io 630x500 y 1260x1000 HD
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

# 1. Pose de Gogeta (Stance de combate SSJ agresivo)
gogeta_arm = bpy.data.objects.get("Gogeta_Root")
if gogeta_arm and gogeta_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = gogeta_arm
    bpy.ops.object.mode_set(mode='POSE')
    pb = gogeta_arm.pose.bones
    if "ShoulderR" in pb:
        pb["ShoulderR"].rotation_mode = 'XYZ'
        pb["ShoulderR"].rotation_euler = (math.radians(-10), math.radians(-35), math.radians(-55))
    if "ElbowR" in pb:
        pb["ElbowR"].rotation_mode = 'XYZ'
        pb["ElbowR"].rotation_euler = (math.radians(-50), math.radians(10), math.radians(70))
    if "ShoulderL" in pb:
        pb["ShoulderL"].rotation_mode = 'XYZ'
        pb["ShoulderL"].rotation_euler = (math.radians(25), math.radians(20), math.radians(45))
    if "ElbowL" in pb:
        pb["ElbowL"].rotation_mode = 'XYZ'
        pb["ElbowL"].rotation_euler = (math.radians(-65), math.radians(0), math.radians(-50))
    if "Spine" in pb:
        pb["Spine"].rotation_mode = 'XYZ'
        pb["Spine"].rotation_euler = (math.radians(20), math.radians(-15), math.radians(10))
    if "HipR" in pb:
        pb["HipR"].rotation_mode = 'XYZ'
        pb["HipR"].rotation_euler = (math.radians(25), 0, math.radians(15))
    if "HipL" in pb:
        pb["HipL"].rotation_mode = 'XYZ'
        pb["HipL"].rotation_euler = (math.radians(-30), 0, math.radians(-10))
    bpy.ops.object.mode_set(mode='OBJECT')

# 2. Pose de Lego Batman (Brazos flexionados atacando en picada)
batman_arm = bpy.data.objects.get("Armature")
if batman_arm and batman_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = batman_arm
    bpy.ops.object.mode_set(mode='POSE')
    bb = batman_arm.pose.bones
    if "arm_r" in bb:
        bb["arm_r"].rotation_mode = 'XYZ'
        bb["arm_r"].rotation_euler = (math.radians(-55), 0, math.radians(-35))
    if "arm_l" in bb:
        bb["arm_l"].rotation_mode = 'XYZ'
        bb["arm_l"].rotation_euler = (math.radians(45), 0, math.radians(25))
    if "leg_r" in bb:
        bb["leg_r"].rotation_mode = 'XYZ'
        bb["leg_r"].rotation_euler = (math.radians(35), 0, 0)
    if "leg_l" in bb:
        bb["leg_l"].rotation_mode = 'XYZ'
        bb["leg_l"].rotation_euler = (math.radians(-25), 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')

# 3. Pose de Sakuya Izayoi (Pose elegante de combate, bajando brazos de T-pose)
sakuya_arm = bpy.data.objects.get("Sakuya_Root")
if sakuya_arm and sakuya_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = sakuya_arm
    bpy.ops.object.mode_set(mode='POSE')
    sb = sakuya_arm.pose.bones
    if "arm_L" in sb:
        sb["arm_L"].rotation_mode = 'XYZ'
        sb["arm_L"].rotation_euler = (math.radians(-35), math.radians(10), math.radians(50))
    if "elbow_L" in sb:
        sb["elbow_L"].rotation_mode = 'XYZ'
        sb["elbow_L"].rotation_euler = (math.radians(-50), 0, 0)
    if "arm_L.001" in sb: # Arm R en gltf
        sb["arm_L.001"].rotation_mode = 'XYZ'
        sb["arm_L.001"].rotation_euler = (math.radians(20), math.radians(-10), math.radians(-45))
    if "elbow_L.001" in sb:
        sb["elbow_L.001"].rotation_mode = 'XYZ'
        sb["elbow_L.001"].rotation_euler = (math.radians(-40), 0, 0)
    bpy.ops.object.mode_set(mode='OBJECT')

# 4. Ajustes de Escala y Posición
scales = {
    "gogeta": 0.95,
    "hornet": 1.15,
    "batman": 0.90,
    "sakuya": 0.11,
    "sans": 0.00028, # Escala equilibrada para que se vea su silueta completa
}
for name, emp in imported.items():
    s = scales.get(name, 1.0)
    emp.scale = (s, s, s)

# Posicionamiento cinematográfico convergente
transforms = {
    # name: (x, y, z, rot_x_deg, rot_y_deg, rot_z_deg)
    "gogeta":  (-2.5, 0.1,  0.4,   12,  -8,   65),   # Carga desde izquierda abajo
    "hornet":  (-1.4, 0.7,  2.2,   30, -20,   40),   # Picada aérea superior izquierda
    "batman":  ( 1.3, 0.7,  2.1,   30,  20,  -40),   # Salto aéreo superior derecha
    "sakuya":  ( 2.4, 0.1,  0.3,   12,   8,  -65),   # Avance elegante desde derecha abajo
    "sans":    ( 0.0, 1.1,  1.75),                   # Centro superior, bajado para ver cabeza y cuerpo
}

for name, emp in imported.items():
    if name in transforms:
        t = transforms[name]
        emp.location.x = t[0]
        emp.location.y = t[1]
        emp.location.z = t[2]
        if len(t) > 3:
            emp.rotation_euler = (math.radians(t[3]), math.radians(t[4]), math.radians(t[5]))

# Si Sans tiene offset en su RootNode interno, lo centramos
sans_root = bpy.data.objects.get("ROOT_sans")
if sans_root:
    # Sans en el centro alto
    sans_root.location = (0.0, 1.3, 1.7)
    sans_root.rotation_euler = (math.radians(12), 0, 0)

# Plataforma de combate inferior (estética Smash Bros Battlefield)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.4, -0.9))
stage = bpy.context.active_object
stage.scale = (8.5, 3.6, 0.5)

stage_mat = bpy.data.materials.new("StageMat")
stage_mat.use_nodes = True
bsdf = stage_mat.node_tree.nodes.get("Principled BSDF")
if bsdf:
    bsdf.inputs['Base Color'].default_value = (0.05, 0.07, 0.12, 1.0)
    bsdf.inputs['Metallic'].default_value = 0.8
    bsdf.inputs['Roughness'].default_value = 0.25
stage.data.materials.append(stage_mat)

# Borde Neón cian en la plataforma
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.4, -0.63))
neon_trim = bpy.context.active_object
neon_trim.scale = (8.6, 3.65, 0.06)

neon_mat = bpy.data.materials.new("NeonTrimMat")
neon_mat.use_nodes = True
nbsdf = neon_mat.node_tree.nodes.get("Principled BSDF")
if nbsdf:
    nbsdf.inputs['Base Color'].default_value = (0.1, 0.8, 1.0, 1.0)
    if 'Emission Color' in nbsdf.inputs:
        nbsdf.inputs['Emission Color'].default_value = (0.1, 0.85, 1.0, 1.0)
        nbsdf.inputs['Emission Strength'].default_value = 8.0
neon_trim.data.materials.append(neon_mat)

# Núcleo de Energía Central (Clash Burst Smash)
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=0.32, location=(0, 0.5, 1.35))
burst = bpy.context.active_object
b_mat = bpy.data.materials.new("BurstMat")
b_mat.use_nodes = True
bbsdf = b_mat.node_tree.nodes.get("Principled BSDF")
if bbsdf:
    bbsdf.inputs['Base Color'].default_value = (1.0, 0.95, 0.7, 1.0)
    if 'Emission Color' in bbsdf.inputs:
        bbsdf.inputs['Emission Color'].default_value = (1.0, 0.85, 0.35, 1.0)
        bbsdf.inputs['Emission Strength'].default_value = 20.0
burst.data.materials.append(b_mat)

# Rayos de impacto dinámicos
for rot_angle in [18, -22, 60, -65, 110, -115]:
    bpy.ops.mesh.primitive_cylinder_add(radius=0.035, depth=1.8, location=(0, 0.5, 1.35))
    ray = bpy.context.active_object
    ray.rotation_euler = (0, math.radians(rot_angle), 0)
    ray.data.materials.append(b_mat)

# Luces
sun_key_data = bpy.data.lights.new(name="SunKey", type='SUN')
sun_key_data.energy = 5.2
sun_key_data.color = (1.0, 0.96, 0.92)
sun_key = bpy.data.objects.new("SunKey", sun_key_data)
bpy.context.collection.objects.link(sun_key)
sun_key.rotation_euler = (math.radians(38), math.radians(-12), math.radians(25))

sun_rim_data = bpy.data.lights.new(name="SunRim", type='SUN')
sun_rim_data.energy = 4.5
sun_rim_data.color = (0.25, 0.7, 1.0)
sun_rim = bpy.data.objects.new("SunRim", sun_rim_data)
bpy.context.collection.objects.link(sun_rim)
sun_rim.rotation_euler = (math.radians(-25), math.radians(15), math.radians(160))

center_burst_light = bpy.data.lights.new(name="CenterOmni", type='POINT')
center_burst_light.energy = 900.0
center_burst_light.color = (1.0, 0.85, 0.4)
center_burst_light.shadow_soft_size = 0.5
omni_obj = bpy.data.objects.new("CenterOmni", center_burst_light)
bpy.context.collection.objects.link(omni_obj)
omni_obj.location = (0, 0.5, 1.35)

# Fondo cósmico
world = bpy.data.worlds.new("CosmicWorld")
bpy.context.scene.world = world
world.use_nodes = True
wnodes = world.node_tree.nodes
wnodes.clear()
w_out = wnodes.new('ShaderNodeOutputWorld')
w_bg = wnodes.new('ShaderNodeBackground')
w_bg.inputs['Color'].default_value = (0.015, 0.02, 0.065, 1.0)
w_bg.inputs['Strength'].default_value = 0.45
world.node_tree.links.new(w_bg.outputs['Background'], w_out.inputs['Surface'])

# Cámara ajustada para el ratio itch.io (1260x1000 / 630x500)
cam_data = bpy.data.cameras.new("HeroCamera")
cam_data.lens = 40
cam = bpy.data.objects.new("HeroCamera", cam_data)
bpy.context.collection.objects.link(cam)
cam.location = (0, -7.8, 1.65)
cam.rotation_euler = (math.radians(84), 0, 0)
bpy.context.scene.camera = cam

# Configuración de Render
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'

# 1. Render HD (1260x1000)
scene.render.resolution_x = 1260
scene.render.resolution_y = 1000
scene.render.resolution_percentage = 100
scene.render.filepath = OUTPUT_HD
print("[RENDER] Procesando HD V3...")
bpy.ops.render.render(write_still=True)
print(f"[OK] HD guardado: {OUTPUT_HD}")

# 2. Render Estándar itch.io (630x500)
scene.render.resolution_x = 630
scene.render.resolution_y = 500
scene.render.filepath = OUTPUT_STD
print("[RENDER] Procesando Estándar V3...")
bpy.ops.render.render(write_still=True)
print(f"[OK] Estándar guardado: {OUTPUT_STD}")

# Copiar a Artifacts
os.makedirs(os.path.dirname(ARTIFACT), exist_ok=True)
shutil.copy2(OUTPUT_HD, ARTIFACT)
print(f"[OK] Artifact copiado: {ARTIFACT}")
print("V3_COMPLETO_EXITOSAMENTE")
