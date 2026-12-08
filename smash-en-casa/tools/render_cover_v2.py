"""
Cover Art 3D V2 — Smash En Casa
Posicionamiento cinematográfico dinámico:
- Encuadre centrado (cámara reorientada para ver de pies a cabeza a todos los luchadores)
- Suelo más abajo para que los personajes sean los protagonistas
- Poses de combate usando rotación de huesos y orientación hacia el punto de choque
- Iluminación dramática estilo Smash Bros / Dragon Ball FighterZ
- Fondo cósmico degradado
"""

import bpy
import math
import os
import shutil

# 1. Reset limpio
bpy.ops.wm.read_factory_settings(use_empty=True)

CHARS_DIR = r"C:\Users\Ram_102Gb\Desktop\Smash-en-casa-SC-\smash-en-casa\characters"
OUTPUT_HD  = r"C:\Users\Ram_102Gb\Desktop\Smash_En_Casa_Cover_3D_HD.png"
OUTPUT_STD = r"C:\Users\Ram_102Gb\Desktop\Smash_En_Casa_Cover_3D_630x500.png"
ARTIFACT   = r"C:\Users\Ram_102Gb\.gemini\antigravity\brain\44197bcc-bae2-4262-954c-19b11d5da622\Smash_En_Casa_Cover_3D.png"

# Lista de modelos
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

# Poses dinámicas en Armatures
# Gogeta
gogeta_arm = bpy.data.objects.get("Gogeta_Root")
if gogeta_arm and gogeta_arm.type == 'ARMATURE':
    bpy.context.view_layer.objects.active = gogeta_arm
    bpy.ops.object.mode_set(mode='POSE')
    pbones = gogeta_arm.pose.bones
    # Bajar brazos de T-pose a pose de pelea / carga
    if "ShoulderR" in pbones:
        pbones["ShoulderR"].rotation_mode = 'XYZ'
        pbones["ShoulderR"].rotation_euler = (math.radians(20), math.radians(-30), math.radians(-50))
    if "ElbowR" in pbones:
        pbones["ElbowR"].rotation_mode = 'XYZ'
        pbones["ElbowR"].rotation_euler = (math.radians(-40), math.radians(0), math.radians(60))
    if "ShoulderL" in pbones:
        pbones["ShoulderL"].rotation_mode = 'XYZ'
        pbones["ShoulderL"].rotation_euler = (math.radians(-20), math.radians(30), math.radians(50))
    if "ElbowL" in pbones:
        pbones["ElbowL"].rotation_mode = 'XYZ'
        pbones["ElbowL"].rotation_euler = (math.radians(-30), math.radians(0), math.radians(-60))
    if "Spine" in pbones:
        pbones["Spine"].rotation_mode = 'XYZ'
        pbones["Spine"].rotation_euler = (math.radians(15), 0, math.radians(-10))
    bpy.ops.object.mode_set(mode='OBJECT')

# Poses en Sakuya si tiene Armature
for obj in bpy.data.objects:
    if "Sakuya" in obj.name and obj.type == 'ARMATURE':
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode='POSE')
        for b in obj.pose.bones:
            if "arm" in b.name.lower() or "shoulder" in b.name.lower() or "hand" in b.name.lower():
                b.rotation_mode = 'XYZ'
                if "r" in b.name.lower():
                    b.rotation_euler = (math.radians(-30), math.radians(0), math.radians(-45))
                elif "l" in b.name.lower():
                    b.rotation_euler = (math.radians(-30), math.radians(0), math.radians(45))
        bpy.ops.object.mode_set(mode='OBJECT')

# Escalas ajustadas (proporciones balanceadas)
scales = {
    "gogeta": 0.95,
    "hornet": 1.10,
    "batman": 0.85,
    "sakuya": 0.105,
    "sans": 0.00030, # Reducido para que entre perfecto de cuerpo entero
}
for name, emp in imported.items():
    s = scales.get(name, 1.0)
    emp.scale = (s, s, s)

# Posiciones: Vórtice dinámico de convergencia hacia el centro (0, 0, 1.5)
# Cada luchador apunta y se abalanza hacia el destello central
transforms = {
    # name: (x, y, z, rot_x_deg, rot_y_deg, rot_z_deg)
    "gogeta":  (-2.3, 0.2, 0.4,   10, -5,   60),   # En tierra / carrera impulsándose
    "hornet":  (-1.4, 0.8, 2.5,   25, -15,  35),   # Aérea con aguja en picado
    "batman":  ( 1.3, 0.8, 2.4,   25,  15, -35),   # Aéreo saltando con capa
    "sakuya":  ( 2.2, 0.2, 0.3,   10,   5, -60),   # En tierra preparando cuchillos
    "sans":    ( 0.0, 1.2, 3.4,   20,   0,   0),   # En la cima sonriendo
}

for name, emp in imported.items():
    if name in transforms:
        px, py, pz, rx, ry, rz = transforms[name]
        emp.location = (px, py, pz)
        emp.rotation_euler = (math.radians(rx), math.radians(ry), math.radians(rz))

# Plataforma de combate inferior (bajada para no tapar)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.2, -0.9))
stage = bpy.context.active_object
stage.scale = (8.5, 3.5, 0.5)

stage_mat = bpy.data.materials.new("StageMat")
stage_mat.use_nodes = True
bsdf = stage_mat.node_tree.nodes.get("Principled BSDF")
if bsdf:
    bsdf.inputs['Base Color'].default_value = (0.04, 0.05, 0.10, 1.0)
    bsdf.inputs['Metallic'].default_value = 0.85
    bsdf.inputs['Roughness'].default_value = 0.25
stage.data.materials.append(stage_mat)

# Borde Neón azul/cian en la plataforma
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.2, -0.63))
neon_trim = bpy.context.active_object
neon_trim.scale = (8.6, 3.55, 0.06)

neon_mat = bpy.data.materials.new("NeonTrimMat")
neon_mat.use_nodes = True
nbsdf = neon_mat.node_tree.nodes.get("Principled BSDF")
if nbsdf:
    nbsdf.inputs['Base Color'].default_value = (0.1, 0.8, 1.0, 1.0)
    if 'Emission Color' in nbsdf.inputs:
        nbsdf.inputs['Emission Color'].default_value = (0.1, 0.8, 1.0, 1.0)
        nbsdf.inputs['Emission Strength'].default_value = 6.0
neon_trim.data.materials.append(neon_mat)

# Núcleo de Energía Central (Clash Burst)
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=0.28, location=(0, 0.5, 1.6))
burst = bpy.context.active_object
b_mat = bpy.data.materials.new("BurstMat")
b_mat.use_nodes = True
bbsdf = b_mat.node_tree.nodes.get("Principled BSDF")
if bbsdf:
    bbsdf.inputs['Base Color'].default_value = (1.0, 0.95, 0.7, 1.0)
    if 'Emission Color' in bbsdf.inputs:
        bbsdf.inputs['Emission Color'].default_value = (1.0, 0.88, 0.4, 1.0)
        bbsdf.inputs['Emission Strength'].default_value = 25.0
burst.data.materials.append(b_mat)

# Rayos de impacto cruzados en el centro
for rot_angle in [25, -25, 75, -75]:
    bpy.ops.mesh.primitive_cylinder_add(radius=0.03, depth=1.6, location=(0, 0.5, 1.6))
    ray = bpy.context.active_object
    ray.rotation_euler = (0, math.radians(rot_angle), 0)
    ray.data.materials.append(b_mat)

# Luces
sun_key_data = bpy.data.lights.new(name="SunKey", type='SUN')
sun_key_data.energy = 5.0
sun_key_data.color = (1.0, 0.95, 0.88)
sun_key = bpy.data.objects.new("SunKey", sun_key_data)
bpy.context.collection.objects.link(sun_key)
sun_key.rotation_euler = (math.radians(40), math.radians(-10), math.radians(30))

sun_rim_data = bpy.data.lights.new(name="SunRim", type='SUN')
sun_rim_data.energy = 4.0
sun_rim_data.color = (0.3, 0.7, 1.0)
sun_rim = bpy.data.objects.new("SunRim", sun_rim_data)
bpy.context.collection.objects.link(sun_rim)
sun_rim.rotation_euler = (math.radians(-25), math.radians(20), math.radians(160))

center_burst_light = bpy.data.lights.new(name="CenterOmni", type='POINT')
center_burst_light.energy = 800.0
center_burst_light.color = (1.0, 0.85, 0.4)
center_burst_light.shadow_soft_size = 0.4
omni_obj = bpy.data.objects.new("CenterOmni", center_burst_light)
bpy.context.collection.objects.link(omni_obj)
omni_obj.location = (0, 0.5, 1.6)

# Fondo cósmico en World
world = bpy.data.worlds.new("CosmicWorld")
bpy.context.scene.world = world
world.use_nodes = True
wnodes = world.node_tree.nodes
wnodes.clear()
w_out = wnodes.new('ShaderNodeOutputWorld')
w_bg = wnodes.new('ShaderNodeBackground')
w_bg.inputs['Color'].default_value = (0.015, 0.02, 0.06, 1.0)
w_bg.inputs['Strength'].default_value = 0.5
world.node_tree.links.new(w_bg.outputs['Background'], w_out.inputs['Surface'])

# Cámara perfectamente ajustada: encuadre de 1260x1000 (aspect 1.26)
cam_data = bpy.data.cameras.new("HeroCamera")
cam_data.lens = 38
cam = bpy.data.objects.new("HeroCamera", cam_data)
bpy.context.collection.objects.link(cam)
# Altura y distancia para abarcar desde Sans arriba hasta la plataforma abajo
cam.location = (0, -7.5, 1.9)
cam.rotation_euler = (math.radians(85), 0, 0)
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
print("[RENDER] Procesando HD...")
bpy.ops.render.render(write_still=True)
print(f"[OK] HD guardado: {OUTPUT_HD}")

# 2. Render Estándar itch.io (630x500)
scene.render.resolution_x = 630
scene.render.resolution_y = 500
scene.render.filepath = OUTPUT_STD
print("[RENDER] Procesando Estándar...")
bpy.ops.render.render(write_still=True)
print(f"[OK] Estándar guardado: {OUTPUT_STD}")

# Copiar a Artifacts
os.makedirs(os.path.dirname(ARTIFACT), exist_ok=True)
shutil.copy2(OUTPUT_HD, ARTIFACT)
print(f"[OK] Artifact copiado: {ARTIFACT}")
print("RENDER_COMPLETO_EXITOSAMENTE")
