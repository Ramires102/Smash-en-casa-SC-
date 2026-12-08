"""
Blender 5.1 headless script â€” Smash En Casa 3D Cover Art
Optimizada para velocidad y estabilidad:
- Excluye el armature de Miyabi pesado (carga el modelo limpio sin bones recursivos)
- Usa engine 'BLENDER_EEVEE' compatible con Blender 5.1
- Escala corregida para cada luchador
- ComposiciÃ³n convergente dinÃ¡mica de choque hacia el centro
"""

import bpy
import math
import os
import shutil

# 0. Limpiar escena por defecto
bpy.ops.wm.read_factory_settings(use_empty=True)

CHARS_DIR = r"C:\Users\Ram_102Gb\Desktop\Smash-en-casa-SC-\smash-en-casa\characters"
OUTPUT_HD  = r"C:\Users\Ram_102Gb\Desktop\Smash_En_Casa_Cover_3D_HD.png"
OUTPUT_STD = r"C:\Users\Ram_102Gb\Desktop\Smash_En_Casa_Cover_3D_630x500.png"
ARTIFACT   = r"C:\Users\Ram_102Gb\.gemini\antigravity\brain\44197bcc-bae2-4262-954c-19b11d5da622\Smash_En_Casa_Cover_3D.png"

# Modelos exactos disponibles en el proyecto
models = {
    "gogeta":  os.path.join(CHARS_DIR, "gogeta_ssj", "gogeta_ssj.glb"),
    "hornet":  os.path.join(CHARS_DIR, "hornet", "hornet.glb"),
    "batman":  os.path.join(CHARS_DIR, "lego_batman", "lego_batman.glb"),
    "sakuya":  os.path.join(CHARS_DIR, "sakuya", "sakuya.glb"),
    "sans":    os.path.join(CHARS_DIR, "sans", "sans.glb"),
}

imported_groups = {}

for name, filepath in models.items():
    if not os.path.isfile(filepath):
        print(f"[SKIP] No existe: {filepath}")
        continue
    
    before = set(bpy.data.objects.keys())
    print(f"[IMPORT] Cargando {name}...")
    bpy.ops.import_scene.gltf(filepath=filepath)
    after = set(bpy.data.objects.keys())
    new_objs = [bpy.data.objects[k] for k in (after - before)]
    
    empty = bpy.data.objects.new(f"ROOT_{name}", None)
    bpy.context.collection.objects.link(empty)
    
    for obj in new_objs:
        if obj.parent is None:
            obj.parent = empty
            
    imported_groups[name] = empty

# CÃ¡lculo de escala normalizada
TARGET_H = 2.4

scales_manual = {
    "gogeta": 0.85,
    "hornet": 0.95,
    "batman": 0.90,
    "sakuya": 0.11,
    "sans": 0.00045,
}

for name, empty in imported_groups.items():
    s = scales_manual.get(name, 1.0)
    empty.scale = (s, s, s)

# ComposiciÃ³n convergente: Todos saltando / cargando hacia el nÃºcleo (0, 0, 1.0)
transforms = {
    # name: (pos_x, pos_y, pos_z, rot_x_deg, rot_y_deg, rot_z_deg)
    "gogeta":  (-2.4, 0.4, 0.2,   5,   0,   55),   # Carga desde izquierda
    "hornet":  (-1.3, 1.4, 1.8,  15, -10,   30),   # Salto aÃ©reo picado izq
    "batman":  ( 1.3, 1.4, 1.7,  15,  10,  -30),   # Salto con batarang der
    "sakuya":  ( 2.4, 0.3, 0.1,   5,   0,  -55),   # Daga en mano desde derecha
    "sans":    ( 0.0, 1.8, 2.5,  20,   0,    0),   # Flotando arriba al centro
}

for name, empty in imported_groups.items():
    if name in transforms:
        px, py, pz, rx, ry, rz = transforms[name]
        empty.location = (px, py, pz)
        empty.rotation_euler = (math.radians(rx), math.radians(ry), math.radians(rz))

# EscenografÃ­a: Plataforma de combate estilo Smash
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, -0.6))
stage_base = bpy.context.active_object
stage_base.name = "Stage_Platform"
stage_base.scale = (7.5, 3.2, 0.4)

stage_mat = bpy.data.materials.new("StageMaterial")
stage_mat.use_nodes = True
nodes = stage_mat.node_tree.nodes
bsdf = nodes.get("Principled BSDF")
if bsdf:
    bsdf.inputs['Base Color'].default_value = (0.05, 0.07, 0.12, 1.0)
    bsdf.inputs['Roughness'].default_value = 0.2
    bsdf.inputs['Metallic'].default_value = 0.7
stage_base.data.materials.append(stage_mat)

# Borde NeÃ³n brillante en la plataforma
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, -0.38))
stage_neon = bpy.context.active_object
stage_neon.name = "Stage_Neon_Trim"
stage_neon.scale = (7.6, 3.25, 0.06)

neon_mat = bpy.data.materials.new("NeonMaterial")
neon_mat.use_nodes = True
n_bsdf = neon_mat.node_tree.nodes.get("Principled BSDF")
if n_bsdf:
    n_bsdf.inputs['Base Color'].default_value = (0.2, 0.8, 1.0, 1.0)
    if 'Emission Color' in n_bsdf.inputs:
        n_bsdf.inputs['Emission Color'].default_value = (0.2, 0.8, 1.0, 1.0)
        n_bsdf.inputs['Emission Strength'].default_value = 5.0
stage_neon.data.materials.append(neon_mat)

# NÃºcleo de Impacto / ExplosiÃ³n en el centro
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=0.35, location=(0, 0.2, 1.1))
burst_core = bpy.context.active_object
burst_core.name = "ImpactBurst"

burst_mat = bpy.data.materials.new("BurstCoreMaterial")
burst_mat.use_nodes = True
b_bsdf = burst_mat.node_tree.nodes.get("Principled BSDF")
if b_bsdf:
    b_bsdf.inputs['Base Color'].default_value = (1.0, 0.95, 0.7, 1.0)
    if 'Emission Color' in b_bsdf.inputs:
        b_bsdf.inputs['Emission Color'].default_value = (1.0, 0.85, 0.3, 1.0)
        b_bsdf.inputs['Emission Strength'].default_value = 15.0
burst_core.data.materials.append(burst_mat)

# Luces
key_sun_data = bpy.data.lights.new(name="SunKey", type='SUN')
key_sun_data.energy = 4.5
key_sun_data.color = (1.0, 0.96, 0.90)
key_sun = bpy.data.objects.new("SunKey", key_sun_data)
bpy.context.collection.objects.link(key_sun)
key_sun.rotation_euler = (math.radians(45), math.radians(-15), math.radians(25))

rim_sun_data = bpy.data.lights.new(name="SunRim", type='SUN')
rim_sun_data.energy = 3.5
rim_sun_data.color = (0.2, 0.6, 1.0)
rim_sun = bpy.data.objects.new("SunRim", rim_sun_data)
bpy.context.collection.objects.link(rim_sun)
rim_sun.rotation_euler = (math.radians(-30), math.radians(15), math.radians(160))

center_light_data = bpy.data.lights.new(name="PointCenter", type='POINT')
center_light_data.energy = 500.0
center_light_data.color = (1.0, 0.8, 0.4)
center_light_data.shadow_soft_size = 0.5
center_light = bpy.data.objects.new("PointCenter", center_light_data)
bpy.context.collection.objects.link(center_light)
center_light.location = (0, 0.2, 1.1)

# CÃ¡mara
cam_data = bpy.data.cameras.new("MainCam")
cam_data.lens = 42
cam = bpy.data.objects.new("MainCam", cam_data)
bpy.context.collection.objects.link(cam)
cam.location = (0, -6.8, 1.4)
cam.rotation_euler = (math.radians(82), 0, 0)
bpy.context.scene.camera = cam

# Ajustes de render EEVEE
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'

scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'

# 1. Render HD (1260x1000)
scene.render.resolution_x = 1260
scene.render.resolution_y = 1000
scene.render.resolution_percentage = 100
scene.render.filepath = OUTPUT_HD
print(f"[RENDER] Procesando HD 1260x1000...")
bpy.ops.render.render(write_still=True)
print(f"[OK] Guardado HD: {OUTPUT_HD}")

# 2. Render itch.io estÃ¡ndar (630x500)
scene.render.resolution_x = 630
scene.render.resolution_y = 500
scene.render.filepath = OUTPUT_STD
print(f"[RENDER] Procesando 630x500...")
bpy.ops.render.render(write_still=True)
print(f"[OK] Guardado EstÃ¡ndar: {OUTPUT_STD}")

# Copiar a artifacts
os.makedirs(os.path.dirname(ARTIFACT), exist_ok=True)
shutil.copy2(OUTPUT_HD, ARTIFACT)
print(f"[OK] Copia en Artifacts: {ARTIFACT}")

print("FINALIZADO_CON_EXITO")
