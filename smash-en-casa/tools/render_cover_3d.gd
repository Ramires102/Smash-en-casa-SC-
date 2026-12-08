extends Node3D

# Renderer de Cover Art oficial para Smash En Casa
# Genera 1260x1000 HD y 630x500 con los modelos 3D y materiales del juego

var output_hd_path: String = "C:/Users/Ram_102Gb/Desktop/Smash_En_Casa_Cover_3D_HD.png"
var output_std_path: String = "C:/Users/Ram_102Gb/Desktop/Smash_En_Casa_Cover_3D_630x500.png"
var artifact_path: String = "C:/Users/Ram_102Gb/.gemini/antigravity/brain/44197bcc-bae2-4262-954c-19b11d5da622/Smash_En_Casa_Cover_3D.png"

var frames_rendered: int = 0

func _ready() -> void:
	print("Inicializando escena de Cover Art 3D...")
	_setup_environment()
	_setup_stage()
	_setup_fighters()
	_setup_camera()
	_setup_lighting()
	_setup_center_vfx()

func _setup_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.08, 0.12, 0.28, 1.0)
	sky_mat.sky_horizon_color = Color(0.85, 0.40, 0.55, 1.0)
	sky_mat.ground_bottom_color = Color(0.03, 0.04, 0.08, 1.0)
	sky_mat.ground_horizon_color = Color(0.40, 0.15, 0.45, 1.0)
	sky_mat.sun_angle_max = 45.0
	sky.sky_material = sky_mat
	env.sky = sky
	
	# Glow / Bloom para Smash feel
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.25
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	
	we.environment = env
	add_child(we)

func _setup_stage() -> void:
	var stage_scene = load("res://battle/stage.tscn")
	if stage_scene:
		var stage = stage_scene.instantiate()
		add_child(stage)
		stage.position = Vector3(0, -1.8, 0)

func _setup_fighters() -> void:
	# Cargar personajes usando los mismos recursos que usa el juego
	var fighters_info = [
		{
			"id": "gogeta",
			"scene": "res://characters/gogeta_ssj/gogeta_ssj.tscn",
			"scale": 1.15,
			"pos": Vector3(-3.2, 0.4, 0.2),
			"rot_y": deg_to_rad(65.0),
			"rot_x": deg_to_rad(-5.0)
		},
		{
			"id": "hornet",
			"scene": "res://characters/hornet/hornet.glb",
			"scale": 1.25,
			"pos": Vector3(-1.7, 2.3, 0.5),
			"rot_y": deg_to_rad(40.0),
			"rot_x": deg_to_rad(15.0),
			"rot_z": deg_to_rad(-15.0)
		},
		{
			"id": "lego_batman",
			"scene": "res://characters/lego_batman/lego_batman.glb",
			"scale": 1.0,
			"pos": Vector3(1.8, 2.2, 0.4),
			"rot_y": deg_to_rad(-45.0),
			"rot_x": deg_to_rad(15.0),
			"rot_z": deg_to_rad(15.0)
		},
		{
			"id": "miyabi",
			"scene": "res://characters/miyabi/miyabi.glb",
			"scale": 1.35,
			"pos": Vector3(3.3, 0.5, 0.2),
			"rot_y": deg_to_rad(-65.0),
			"rot_x": deg_to_rad(-5.0)
		},
		{
			"id": "sakuya",
			"scene": "res://characters/sakuya/sakuya.tscn",
			"scale": 0.125, # Sakuya data tiene scale 0.1
			"pos": Vector3(-0.1, -0.6, 1.2),
			"rot_y": deg_to_rad(0.0),
			"rot_x": deg_to_rad(-8.0)
		},
		{
			"id": "sans",
			"scene": "res://characters/sans/sans.tscn",
			"scale": 0.00038, # Sans data tiene scale 0.0003
			"pos": Vector3(0.0, 3.6, -0.8),
			"rot_y": deg_to_rad(0.0),
			"rot_x": deg_to_rad(10.0)
		}
	]
	
	for f in fighters_info:
		var scene_res = load(f["scene"])
		if scene_res:
			var inst = scene_res.instantiate()
			var container = Node3D.new()
			container.name = "Fighter_" + f["id"]
			add_child(container)
			container.add_child(inst)
			
			container.position = f["pos"]
			container.rotation.y = f["rot_y"]
			container.rotation.x = f["rot_x"]
			if f.has("rot_z"):
				container.rotation.z = f["rot_z"]
				
			var s: float = f["scale"]
			inst.scale = Vector3(s, s, s)
			print("Instanciado: ", f["id"], " en ", container.position)
		else:
			print("No se pudo cargar: ", f["scene"])

func _setup_camera() -> void:
	var cam := Camera3D.new()
	cam.name = "CoverCamera"
	cam.current = true
	cam.fov = 42.0
	# Posición calculada para enmarcar todos los personajes y el centro
	cam.position = Vector3(0.0, 1.35, 7.8)
	cam.look_at(Vector3(0.0, 1.1, 0.0), Vector3.UP)
	add_child(cam)

func _setup_lighting() -> void:
	# Sol principal cálido
	var sun := DirectionalLight3D.new()
	sun.name = "KeySun"
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.light_energy = 2.2
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-35, 30, 0)
	add_child(sun)
	
	# Rim light fría desde atrás
	var rim := DirectionalLight3D.new()
	rim.name = "RimLight"
	rim.light_color = Color(0.45, 0.75, 1.0)
	rim.light_energy = 1.8
	rim.rotation_degrees = Vector3(25, -150, 0)
	add_child(rim)
	
	# Luz de relleno inferior desde el escenario
	var fill := DirectionalLight3D.new()
	fill.name = "FillLight"
	fill.light_color = Color(0.9, 0.5, 0.7)
	fill.light_energy = 0.8
	fill.rotation_degrees = Vector3(60, 0, 0)
	add_child(fill)

func _setup_center_vfx() -> void:
	# Destello / punto de choque en el centro de convergencia
	var center_light := OmniLight3D.new()
	center_light.name = "ClashBurst"
	center_light.position = Vector3(0.0, 1.1, 0.5)
	center_light.light_color = Color(1.0, 0.85, 0.4)
	center_light.light_energy = 4.0
	center_light.omni_range = 5.0
	center_light.omni_attenuation = 1.2
	add_child(center_light)
	
	# Esfera brillante en el núcleo del impacto
	var mesh_inst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	mesh_inst.mesh = sphere
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.9, 0.6, 0.9)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.8, 0.3)
	mat.emission_energy_multiplier = 4.5
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0.0, 1.1, 0.5)
	add_child(mesh_inst)

func _process(_delta: float) -> void:
	frames_rendered += 1
	# Esperar 4 frames para que los shaders, sky y transformaciones se inicialicen
	if frames_rendered == 5:
		_capture_and_save()

func _capture_and_save() -> void:
	var viewport = get_viewport()
	var img = viewport.get_texture().get_image()
	
	if img == null or img.is_empty():
		print("Error: la imagen capturada está vacía.")
		get_tree().quit(1)
		return
		
	print("Captura original: ", img.get_width(), "x", img.get_height())
	
	# Guardar HD (1260x1000)
	var img_hd = img.duplicate()
	img_hd.resize(1260, 1000, Image.INTERPOLATE_LANCZOS)
	var err_hd = img_hd.save_png(output_hd_path)
	print("HD guardado en: ", output_hd_path, " (res: ", err_hd, ")")
	
	# Guardar Estándar itch.io (630x500)
	var img_std = img.duplicate()
	img_std.resize(630, 500, Image.INTERPOLATE_LANCZOS)
	var err_std = img_std.save_png(output_std_path)
	print("Standard guardado en: ", output_std_path, " (res: ", err_std, ")")
	
	# Guardar copia en artifacts
	img_hd.save_png(artifact_path)
	print("Artifact guardado en: ", artifact_path)
	
	print("¡Render 3D completado con éxito!")
	get_tree().quit(0)
