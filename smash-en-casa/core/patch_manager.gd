# ==============================================================================
# PatchManager (Autoload: PatchManager)
# ==============================================================================
# Gestiona el ciclo de vida de las actualizaciones y notas de parche del juego:
#   1. Escanea la carpeta modular "res://patches/" para cargar notas de parche (.json).
#   2. Detecta si el jugador tiene parches nuevos sin ver al iniciar el juego.
#   3. Persiste el estado de parches vistos en "user://seen_patches.json".
#   4. Sincroniza y mantiene actualizado el archivo histórico "data/patch_notes.md"
#      y "PATCH_NOTES.md" para que tanto desarrolladores como jugadores puedan
#      consultar todos los cambios históricos en cualquier momento.
# ==============================================================================
class_name PatchNotesManager
extends Node

const PATCHES_DIR: String = "res://patches/"
const SEEN_PATCHES_FILE: String = "user://seen_patches.json"
const MARKDOWN_DATA_PATH: String = "res://data/patch_notes.md"
const MARKDOWN_ROOT_PATH: String = "res://PATCH_NOTES.md"

signal patch_seen(version_id: String)
signal patches_reloaded

var _all_patches: Array[Dictionary] = []
var _seen_versions: Array[String] = []
var _last_seen_version: String = ""

func _ready() -> void:
	_load_seen_state()
	reload_patches()

## Recarga todos los parches desde disco y sincroniza el archivo markdown histórico.
func reload_patches() -> void:
	_all_patches = _scan_patches_from_disk()
	sync_markdown_archive()
	patches_reloaded.emit()

## Devuelve verdadero si existe al menos un parche disponible que el usuario no ha visto.
func has_unseen_patch() -> bool:
	var latest := get_latest_patch()
	if latest.is_empty():
		return false
	var ver: String = str(latest.get("version", ""))
	return not is_patch_seen(ver)

## Obtiene el parche más reciente si no ha sido visto; si ya fue visto, devuelve {}.
func get_latest_unseen_patch() -> Dictionary:
	var latest := get_latest_patch()
	if latest.is_empty():
		return {}
	var ver: String = str(latest.get("version", ""))
	if is_patch_seen(ver):
		return {}
	return latest

## Devuelve el parche más reciente registrado.
func get_latest_patch() -> Dictionary:
	if _all_patches.is_empty():
		return {}
	return _all_patches[0]

## Devuelve la lista completa de parches ordenados de más reciente a más antiguo.
func get_all_patches() -> Array[Dictionary]:
	return _all_patches.duplicate(true)

## Consulta si una versión específica ya fue visualizada por el jugador.
func is_patch_seen(version_str: String) -> bool:
	var normalized: String = _normalize_version(version_str)
	return normalized in _seen_versions

## Marca una versión como vista y persiste el estado en user://seen_patches.json.
func mark_patch_as_seen(version_str: String) -> void:
	var normalized: String = _normalize_version(version_str)
	if normalized == "":
		return
	if not (normalized in _seen_versions):
		_seen_versions.append(normalized)
	_last_seen_version = normalized
	_save_seen_state()
	patch_seen.emit(normalized)

## Escanea el directorio res://patches/ buscando archivos .json ordenados por versión.
func _scan_patches_from_disk() -> Array[Dictionary]:
	var patches: Array[Dictionary] = []
	var dir := DirAccess.open(PATCHES_DIR)
	if not dir:
		# Si no existe la carpeta, la crea automáticamente para el desarrollador
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PATCHES_DIR))
		dir = DirAccess.open(PATCHES_DIR)

	if dir:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				var full_path: String = PATCHES_DIR + file_name
				var patch_dict := _load_patch_file(full_path)
				if not patch_dict.is_empty():
					patches.append(patch_dict)
			file_name = dir.get_next()
		dir.list_dir_end()

	# Ordenar de más reciente a más antiguo según número de versión semántica
	patches.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _compare_versions_desc(str(a.get("version", "")), str(b.get("version", "")))
	)
	return patches

## Carga y valida el archivo JSON de un parche individual.
func _load_patch_file(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		return {}
	var json_text: String = f.get_as_text()
	f.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		push_warning("PatchManager: Error al parsear JSON en %s (línea %d): %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}

	if not (json.data is Dictionary):
		return {}

	var d: Dictionary = json.data
	# Garantizar campos obligatorios con valores por defecto
	if not d.has("game"):
		d["game"] = "Smash en Casa"
	if not d.has("version"):
		d["version"] = "1.0.0"
	if not d.has("title"):
		d["title"] = "Actualización"
	if not d.has("date"):
		d["date"] = ""
	if not d.has("description"):
		d["description"] = ""
	if not d.has("changes"):
		d["changes"] = []
	if not d.has("image"):
		d["image"] = ""
	return d

## Genera y sincroniza el archivo Markdown consolidado (data/patch_notes.md y PATCH_NOTES.md).
func sync_markdown_archive() -> void:
	if _all_patches.is_empty():
		return

	var md_lines: Array[String] = []
	md_lines.append("# HISTORIAL COMPLETO DE PARCHES Y ACTUALIZACIONES")
	md_lines.append("")
	md_lines.append("Aquí se documentan todas las novedades, ajustes de balance, luchadores nuevos y correcciones técnicas de **Smash en Casa**.")
	md_lines.append("")
	md_lines.append("---")
	md_lines.append("")

	for p in _all_patches:
		var ver: String = str(p.get("version", ""))
		var title: String = str(p.get("title", ""))
		var date: String = str(p.get("date", ""))
		var desc: String = str(p.get("description", ""))

		md_lines.append("## Versión %s — %s" % [ver, title])
		if date != "":
			md_lines.append("**Fecha de Lanzamiento:** %s" % date)
		if desc != "":
			md_lines.append("")
			md_lines.append(desc)
		md_lines.append("")

		var changes = p.get("changes", [])
		if changes is Array:
			for section in changes:
				if section is Dictionary:
					var tag: String = str(section.get("tag", "CAMBIOS"))
					md_lines.append("### %s" % tag)
					var items = section.get("items", [])
					if items is Array:
						for item in items:
							md_lines.append("- %s" % str(item))
					md_lines.append("")
				elif section is String:
					md_lines.append("- %s" % section)
			md_lines.append("")

		md_lines.append("---")
		md_lines.append("")

	var full_markdown: String = "\n".join(md_lines)

	# Escribir en data/patch_notes.md (usado internamente por el juego)
	_write_text_file(MARKDOWN_DATA_PATH, full_markdown)
	# Escribir en la raíz del proyecto para lectura externa
	_write_text_file(MARKDOWN_ROOT_PATH, full_markdown)

func _write_text_file(path: String, content: String) -> void:
	var dir_path: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(dir_path)):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(content)
		f.close()

## Carga el registro de parches ya vistos por el usuario desde user://
func _load_seen_state() -> void:
	_seen_versions.clear()
	_last_seen_version = ""
	if not FileAccess.file_exists(SEEN_PATCHES_FILE):
		return
	var f := FileAccess.open(SEEN_PATCHES_FILE, FileAccess.READ)
	if not f:
		return
	var text: String = f.get_as_text()
	f.close()

	var json := JSON.new()
	if json.parse(text) == OK and json.data is Dictionary:
		var data: Dictionary = json.data
		_last_seen_version = str(data.get("last_seen_version", ""))
		var arr = data.get("seen_versions", [])
		if arr is Array:
			for item in arr:
				_seen_versions.append(_normalize_version(str(item)))

## Guarda el registro de parches vistos en user://seen_patches.json
func _save_seen_state() -> void:
	var data: Dictionary = {
		"last_seen_version": _last_seen_version,
		"seen_versions": _seen_versions
	}
	var f := FileAccess.open(SEEN_PATCHES_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()

func _normalize_version(v: String) -> String:
	return v.strip_edges().trim_prefix("v").trim_prefix("V")

## Comparación semántica descendente de versiones (ej: 1.1.0 > 1.0.0)
func _compare_versions_desc(v_a: String, v_b: String) -> bool:
	var parts_a := _parse_semver(v_a)
	var parts_b := _parse_semver(v_b)
	for i in range(maxi(parts_a.size(), parts_b.size())):
		var num_a: int = parts_a[i] if i < parts_a.size() else 0
		var num_b: int = parts_b[i] if i < parts_b.size() else 0
		if num_a != num_b:
			return num_a > num_b
	return v_a > v_b

func _parse_semver(v: String) -> Array[int]:
	var cleaned: String = _normalize_version(v)
	var tokens: PackedStringArray = cleaned.split(".")
	var res: Array[int] = []
	for tok in tokens:
		res.append(tok.to_int())
	return res
