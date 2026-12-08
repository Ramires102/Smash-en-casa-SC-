# ==============================================================================
# PatchNotesPopup (Ventana Modal de Novedades y Parches)
# ==============================================================================
# Presenta al jugador los cambios y novedades de la última versión del juego,
# con una estética inspirada en Super Smash Bros. y en el diseño arcade de
# "Parches.html" (títulos inclinados, etiquetas de colores, plataforma y arte).
# ==============================================================================
class_name PatchNotesPopup
extends Control

signal closed

const FONT_TITLE: Font = preload("res://ui/Fondos de texto/kamikaze_condensed.tres")

#region Referencias a Nodos
@onready var backdrop: ColorRect = $Backdrop
@onready var card_panel: PanelContainer = $CenterAnchor/CardPanel
@onready var title_banner: Label = $CenterAnchor/CardPanel/MainVBox/HeaderHBox/TitleBannerPanel/TitleBanner
@onready var close_x_btn: Button = $CenterAnchor/CardPanel/MainVBox/HeaderHBox/CloseXButton

@onready var tag_game_val: Label = $CenterAnchor/CardPanel/MainVBox/BadgesHBox/GameBadge/GameLabel
@onready var tag_version_val: Label = $CenterAnchor/CardPanel/MainVBox/BadgesHBox/VersionBadge/VersionLabel
@onready var tag_date_val: Label = $CenterAnchor/CardPanel/MainVBox/BadgesHBox/DateBadge/DateLabel

@onready var image_rect: TextureRect = $CenterAnchor/CardPanel/MainVBox/BodyHBox/LeftCol/ImageFrame/ImageRect
@onready var patch_title_lbl: Label = $CenterAnchor/CardPanel/MainVBox/BodyHBox/LeftCol/PatchTitleLabel
@onready var patch_desc_lbl: Label = $CenterAnchor/CardPanel/MainVBox/BodyHBox/LeftCol/PatchDescLabel

@onready var changes_vbox: VBoxContainer = $CenterAnchor/CardPanel/MainVBox/BodyHBox/RightCol/ScrollContainer/ChangesVBox
@onready var dont_show_checkbox: CheckBox = $CenterAnchor/CardPanel/MainVBox/FooterHBox/DontShowCheckbox
@onready var confirm_btn: Button = $CenterAnchor/CardPanel/MainVBox/FooterHBox/ConfirmButton
#endregion

var current_patch: Dictionary = {}
var _sfx_close: AudioStreamWAV = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_sfx_close = UIThemeUtils.synth_tone(880.0, 0.08, 0.35)

	if close_x_btn:
		close_x_btn.pressed.connect(_on_close_pressed)
	if confirm_btn:
		confirm_btn.pressed.connect(_on_close_pressed)
		confirm_btn.grab_focus()

	# Si no se pasó un parche manualmente antes de _ready, carga el último no visto
	if current_patch.is_empty():
		var p: Dictionary = PatchManager.get_latest_unseen_patch()
		if p.is_empty():
			p = PatchManager.get_latest_patch()
		if not p.is_empty():
			setup_patch(p)

	_animate_in()

func setup_patch(patch_data: Dictionary) -> void:
	current_patch = patch_data
	if not is_inside_tree():
		return

	# Metadatos
	var game_name: String = str(patch_data.get("game", "Smash en Casa"))
	var version_str: String = str(patch_data.get("version", "v1.0.0"))
	if not version_str.begins_with("v") and not version_str.begins_with("V"):
		version_str = "v" + version_str
	var date_str: String = str(patch_data.get("date", ""))
	var title_str: String = str(patch_data.get("title", "Actualización del Juego"))
	var desc_str: String = str(patch_data.get("description", ""))

	if tag_game_val: tag_game_val.text = game_name
	if tag_version_val: tag_version_val.text = version_str
	if tag_date_val:
		tag_date_val.text = date_str
		tag_date_val.get_parent().visible = (date_str != "")

	if patch_title_lbl: patch_title_lbl.text = title_str
	if patch_desc_lbl: patch_desc_lbl.text = desc_str

	# Imagen de portada / Banner
	var img_path: String = str(patch_data.get("image", ""))
	if image_rect:
		if img_path != "" and ResourceLoader.exists(img_path):
			image_rect.texture = load(img_path)
			image_rect.visible = true
		else:
			# Fallback a un logo conocido si está disponible
			if ResourceLoader.exists("res://assets/logos/logo_freddy.png"):
				image_rect.texture = load("res://assets/logos/logo_freddy.png")
			image_rect.visible = (image_rect.texture != null)

	# Lista de cambios clasificados
	if changes_vbox:
		for child in changes_vbox.get_children():
			child.queue_free()

		var changes = patch_data.get("changes", [])
		if changes is Array:
			for section in changes:
				if section is Dictionary:
					_build_section_ui(section)
				elif section is String:
					_build_single_bullet(section, Color(0.9, 0.92, 0.95))

func _build_section_ui(section: Dictionary) -> void:
	var tag_title: String = str(section.get("tag", "CAMBIOS"))
	var hex_color: String = str(section.get("color", "#22c55e"))
	var col := Color.from_string(hex_color, Color(0.2, 0.8, 0.4))

	var sec_box := VBoxContainer.new()
	sec_box.add_theme_constant_override("separation", 6)
	changes_vbox.add_child(sec_box)

	# Encabezado con etiqueta tipo cómic/smash
	var tag_panel := PanelContainer.new()
	tag_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var tag_sb := StyleBoxFlat.new()
	tag_sb.bg_color = col
	tag_sb.border_width_left = 2
	tag_sb.border_width_top = 2
	tag_sb.border_width_right = 2
	tag_sb.border_width_bottom = 2
	tag_sb.border_color = Color(0.06, 0.08, 0.12)
	tag_sb.set_corner_radius_all(4)
	tag_sb.content_margin_left = 8
	tag_sb.content_margin_right = 8
	tag_sb.content_margin_top = 2
	tag_sb.content_margin_bottom = 2
	tag_panel.add_theme_stylebox_override("panel", tag_sb)
	sec_box.add_child(tag_panel)

	var tag_lbl := Label.new()
	tag_lbl.text = "✦  %s" % tag_title.to_upper()
	tag_lbl.add_theme_font_override("font", FONT_TITLE)
	tag_lbl.add_theme_font_size_override("font_size", 12)
	tag_lbl.add_theme_color_override("font_color", Color.WHITE if col.get_luminance() < 0.6 else Color(0.05, 0.05, 0.08))
	tag_panel.add_child(tag_lbl)

	# Items
	var items = section.get("items", [])
	if items is Array:
		for item in items:
			_build_single_bullet(str(item), Color(0.88, 0.90, 0.94), sec_box)

	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 10)
	changes_vbox.add_child(sep)

func _build_single_bullet(text: String, font_col: Color, parent: Control = null) -> void:
	var target: Control = parent if parent else changes_vbox
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	target.add_child(row)

	var bullet := Label.new()
	bullet.text = "•"
	bullet.add_theme_font_size_override("font_size", 13)
	bullet.add_theme_color_override("font_color", Color(0.24, 0.68, 0.91))
	row.add_child(bullet)

	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", font_col)
	row.add_child(lbl)

func _animate_in() -> void:
	if not card_panel:
		return
	card_panel.pivot_offset = card_panel.size * 0.5
	card_panel.scale = Vector2(0.85, 0.85)
	modulate.a = 0.0

	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(card_panel, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_close_pressed() -> void:
	var ver: String = str(current_patch.get("version", ""))
	# Si la casilla está marcada (o por defecto), se marca como visto
	if dont_show_checkbox == null or dont_show_checkbox.button_pressed:
		if ver != "":
			PatchManager.mark_patch_as_seen(ver)

	if AudioManager and _sfx_close:
		AudioManager.play_sfx(_sfx_close)

	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(card_panel, "scale", Vector2(0.9, 0.9), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		closed.emit()
		queue_free()
	)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		_on_close_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE)):
		_on_close_pressed()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
			_on_close_pressed()
			get_viewport().set_input_as_handled()
