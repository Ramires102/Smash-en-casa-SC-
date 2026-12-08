# ==============================================================================
# LocalizationService (Autoload: LocalizationManager)
# ==============================================================================
# Administra la traducción en tiempo real del juego para múltiples idiomas:
#   - Español (es) - Predeterminado
#   - English (en) - Inglés internacional
#   - Português (pt) - Portugués (Brasil / Portugal)
#   - 日本語 (ja) - Japonés
#
# Registra catálogos de traducción en el TranslationServer nativo de Godot,
# persiste la selección del jugador en "user://language_settings.json",
# y emite la señal `language_changed` para que toda la UI se actualice al vuelo.
# ==============================================================================
class_name LocalizationService
extends Node

signal language_changed(new_locale: String)

static var instance: LocalizationService = null

const SETTINGS_FILE_PATH: String = "user://language_settings.json"
const DEFAULT_LOCALE: String = "es"

const SUPPORTED_LANGUAGES: Array[Dictionary] = [
	{
		"code": "es",
		"name": "Español",
		"native_name": "Español",
		"flag": "🇪🇸",
		"desc": "Idioma nativo del juego (Latinoamérica / España)"
	},
	{
		"code": "en",
		"name": "English",
		"native_name": "English",
		"flag": "🇺🇸",
		"desc": "Global language for international itch.io players"
	},
	{
		"code": "pt",
		"name": "Português",
		"native_name": "Português",
		"flag": "🇧🇷",
		"desc": "Português do Brasil e Portugal"
	},
	{
		"code": "ja",
		"name": "Japanese",
		"native_name": "日本語",
		"flag": "🇯🇵",
		"desc": "格闘ゲームとアニメコミュニティ向け (Anime & Fighting)"
	}
]

## Diccionario maestro de cadenas por idioma.
const TRANSLATIONS_DATA: Dictionary = {
	"es": {
		# Menú Principal
		"MENU_PRESS_ANY_KEY": "PULSA CUALQUIER BOTÓN PARA EMPEZAR",
		"MENU_VS": "BATALLA VS",
		"MENU_VS_SUB": "HASTA 4 JUGADORES  •  MULTIPLAYER",
		"MENU_TRAINING": "ENTRENAMIENTO",
		"MENU_TRAINING_SUB": "PRÁCTICA LIBRE Y COMBOS",
		"MENU_LEADERBOARD": "CLASIFICACIÓN",
		"MENU_LEADERBOARD_SUB": "TABLA DE LÍDERES Y VICTORIAS",
		"MENU_OPTIONS": "OPCIONES",
		"MENU_OPTIONS_SUB": "SONIDO, PANTALLA Y CONTROLES",
		"MENU_QUIT": "SALIR AL ESCRITORIO",
		"MENU_QUIT_SUB": "CERRAR JUEGO",

		# Navegación y Pestañas de Ajustes
		"TAB_CONTROLS": "  🎮  Controles",
		"TAB_AUDIO": "  🔊  Sonido",
		"TAB_LANGUAGE": "  🌐  Idioma",
		"TAB_CREDITS": "  📜  Créditos",
		"TAB_PATCHES": "  🛠️  Parches",

		"SETTINGS_TITLE_CONTROLS": "CONFIGURACIÓN DE CONTROLES — XBOX CONTROLLER (4 JUGADORES)",
		"SETTINGS_TITLE_AUDIO": "AJUSTES DE AUDIO — VOLUMEN GENERAL, VOCES, MÚSICA Y SFX",
		"SETTINGS_TITLE_LANGUAGE": "AJUSTES DE IDIOMA — SELECCIONAR IDIOMA DEL JUEGO",
		"SETTINGS_TITLE_CREDITS": "CRÉDITOS Y AGRADECIMIENTOS — RECURSOS, MODELOS 3D Y MÚSICA",
		"SETTINGS_TITLE_PATCHES": "NOTAS DE PARCHE — NOVEDADES, BALANCE Y ACTUALIZACIONES",

		# Panel de Idioma
		"LANG_HEADER": "Selección de Idioma / Language",
		"LANG_SUBHEADER": "El idioma seleccionado se aplicará de inmediato en todos los menús y pantallas.",
		"LANG_CURRENT": "Idioma actual activo:",
		"LANG_SELECT_BTN": "Seleccionar",
		"LANG_ACTIVE_BTN": "✓ Activo",
		"LANG_PREVIEW_TITLE": "Previsualización de Textos en Vivo",
		"LANG_RESET_SYSTEM": "🔄  Usar Idioma del Sistema",

		# Menú de Pausa
		"PAUSE_TITLE": "PAUSA",
		"PAUSE_RESUME": "Continuar",
		"PAUSE_OPTIONS": "Opciones / Controles",
		"PAUSE_RESTART": "Reiniciar Combate",
		"PAUSE_MENU": "Salir al Menú Principal",

		# Selección de Personaje y Combate
		"CHARSEL_TITLE": "SELECCIÓN DE LUCHADORES",
		"CHARSEL_PRESS_START": "Pulsa START para unirse",
		"CHARSEL_READY": "¡LISTO!",
		"STAGE_SELECT": "Elegir Escenario",
		"FIGHT_START": "¡A PELEAR!",
		"VICTORY_TITLE": "¡VICTORIA!",
		"VICTORY_REMATCH": "Revancha",

		# Audio
		"AUDIO_TITLE": "Mezcla de Canales de Audio",
		"AUDIO_MASTER": "🔊  Volumen General (Master)",
		"AUDIO_VOICES": "🗣️  Voces y Gritos de Personajes",
		"AUDIO_MUSIC": "🎵  Música y Sonido de Ambiente",
		"AUDIO_SFX": "💥  Efectos de Combate (SFX)",
		"AUDIO_TEST": "▶  Probar",
		"AUDIO_MUTE": "Silenciar",
		"AUDIO_RESET": "↺  Restablecer Predeterminados",

		# Acciones Generales
		"BTN_OK": "OK",
		"BTN_APPLY": "Aplicar",
		"BTN_CANCEL": "Cancelar"
	},
	"en": {
		# Main Menu
		"MENU_PRESS_ANY_KEY": "PRESS ANY BUTTON TO START",
		"MENU_VS": "VS BATTLE",
		"MENU_VS_SUB": "UP TO 4 PLAYERS  •  MULTIPLAYER",
		"MENU_TRAINING": "TRAINING",
		"MENU_TRAINING_SUB": "FREE PRACTICE & COMBOS",
		"MENU_LEADERBOARD": "LEADERBOARD",
		"MENU_LEADERBOARD_SUB": "VICTORIES & RANKING STATS",
		"MENU_OPTIONS": "SETTINGS",
		"MENU_OPTIONS_SUB": "AUDIO, DISPLAY & CONTROLS",
		"MENU_QUIT": "QUIT TO DESKTOP",
		"MENU_QUIT_SUB": "CLOSE GAME",

		# Navigation & Settings Tabs
		"TAB_CONTROLS": "  🎮  Controls",
		"TAB_AUDIO": "  🔊  Audio",
		"TAB_LANGUAGE": "  🌐  Language",
		"TAB_CREDITS": "  📜  Credits",
		"TAB_PATCHES": "  🛠️  Patches",

		"SETTINGS_TITLE_CONTROLS": "CONTROLS SETUP — XBOX CONTROLLER (4 PLAYERS)",
		"SETTINGS_TITLE_AUDIO": "AUDIO MIXER — MASTER, VOICES, MUSIC & SFX",
		"SETTINGS_TITLE_LANGUAGE": "LANGUAGE SETTINGS — SELECT GAME LANGUAGE",
		"SETTINGS_TITLE_CREDITS": "CREDITS & THANKS — ASSETS, 3D MODELS & MUSIC",
		"SETTINGS_TITLE_PATCHES": "PATCH NOTES — UPDATES, BALANCE & NEW FEATURES",

		# Language Panel
		"LANG_HEADER": "Language Selection",
		"LANG_SUBHEADER": "The chosen language will be applied immediately across all game screens.",
		"LANG_CURRENT": "Currently active language:",
		"LANG_SELECT_BTN": "Select",
		"LANG_ACTIVE_BTN": "✓ Active",
		"LANG_PREVIEW_TITLE": "Live Text Preview",
		"LANG_RESET_SYSTEM": "🔄  Use System Language",

		# Pause Menu
		"PAUSE_TITLE": "PAUSE",
		"PAUSE_RESUME": "Resume",
		"PAUSE_OPTIONS": "Settings / Controls",
		"PAUSE_RESTART": "Restart Match",
		"PAUSE_MENU": "Quit to Main Menu",

		# Character Select & Battle
		"CHARSEL_TITLE": "FIGHTER SELECTION",
		"CHARSEL_PRESS_START": "Press START to join",
		"CHARSEL_READY": "READY!",
		"STAGE_SELECT": "Select Stage",
		"FIGHT_START": "FIGHT!",
		"VICTORY_TITLE": "VICTORY!",
		"VICTORY_REMATCH": "Rematch",

		# Audio
		"AUDIO_TITLE": "Audio Channel Mixer",
		"AUDIO_MASTER": "🔊  Master Volume",
		"AUDIO_VOICES": "🗣️  Character Voices & Shouts",
		"AUDIO_MUSIC": "🎵  Music & Ambience",
		"AUDIO_SFX": "💥  Combat Effects (SFX)",
		"AUDIO_TEST": "▶  Test",
		"AUDIO_MUTE": "Mute",
		"AUDIO_RESET": "↺  Reset Defaults",

		# General Actions
		"BTN_OK": "OK",
		"BTN_APPLY": "Apply",
		"BTN_CANCEL": "Cancel"
	},
	"pt": {
		# Menu Principal
		"MENU_PRESS_ANY_KEY": "PRESSIONE QUALQUER BOTÃO PARA COMEÇAR",
		"MENU_VS": "BATALHA VS",
		"MENU_VS_SUB": "ATÉ 4 JOGADORES  •  MULTIPLAYER",
		"MENU_TRAINING": "TREINAMENTO",
		"MENU_TRAINING_SUB": "PRÁTICA LIVRE E COMBOS",
		"MENU_LEADERBOARD": "CLASSIFICAÇÃO",
		"MENU_LEADERBOARD_SUB": "TABELA DE LÍDERES E VITÓRIAS",
		"MENU_OPTIONS": "OPÇÕES",
		"MENU_OPTIONS_SUB": "SOM, TELA E CONTROLES",
		"MENU_QUIT": "SAIR PARA ÁREA DE TRABALHO",
		"MENU_QUIT_SUB": "FECHAR O JOGO",

		# Navegação e Abas de Opções
		"TAB_CONTROLS": "  🎮  Controles",
		"TAB_AUDIO": "  🔊  Áudio",
		"TAB_LANGUAGE": "  🌐  Idioma",
		"TAB_CREDITS": "  📜  Créditos",
		"TAB_PATCHES": "  🛠️  Atualizações",

		"SETTINGS_TITLE_CONTROLS": "CONFIGURAÇÃO DE CONTROLES — XBOX CONTROLLER (4 JOGADORES)",
		"SETTINGS_TITLE_AUDIO": "AJUSTES DE ÁUDIO — VOLUME GERAL, VOZES, MÚSICA E SFX",
		"SETTINGS_TITLE_LANGUAGE": "AJUSTES DE IDIOMA — SELECIONAR IDIOMA DO JOGO",
		"SETTINGS_TITLE_CREDITS": "CRÉDITOS E AGRADECIMENTOS — RECURSOS, MODELOS 3D E MÚSICA",
		"SETTINGS_TITLE_PATCHES": "NOTAS DO PATCH — NOVIDADES, BALANCEAMENTO E ATUALIZAÇÕES",

		# Painel de Idioma
		"LANG_HEADER": "Seleção de Idioma",
		"LANG_SUBHEADER": "O idioma selecionado será aplicado imediatamente em todos os menus.",
		"LANG_CURRENT": "Idioma ativo atualmente:",
		"LANG_SELECT_BTN": "Selecionar",
		"LANG_ACTIVE_BTN": "✓ Ativo",
		"LANG_PREVIEW_TITLE": "Pré-visualização de Textos em Tempo Real",
		"LANG_RESET_SYSTEM": "🔄  Usar Idioma do Sistema",

		# Menu de Pausa
		"PAUSE_TITLE": "PAUSA",
		"PAUSE_RESUME": "Continuar",
		"PAUSE_OPTIONS": "Opções / Controles",
		"PAUSE_RESTART": "Reiniciar Combate",
		"PAUSE_MENU": "Sair para o Menu Principal",

		# Seleção de Personagem e Combate
		"CHARSEL_TITLE": "SELEÇÃO DE LUTADORES",
		"CHARSEL_PRESS_START": "Pressione START para entrar",
		"CHARSEL_READY": "PRONTO!",
		"STAGE_SELECT": "Escolher Cenário",
		"FIGHT_START": "LUTEM!",
		"VICTORY_TITLE": "VITÓRIA!",
		"VICTORY_REMATCH": "Revanche",

		# Áudio
		"AUDIO_TITLE": "Mixagem de Canais de Áudio",
		"AUDIO_MASTER": "🔊  Volume Geral (Master)",
		"AUDIO_VOICES": "🗣️  Vozes e Gritos dos Personagens",
		"AUDIO_MUSIC": "🎵  Música e Ambiente",
		"AUDIO_SFX": "💥  Efeitos de Combate (SFX)",
		"AUDIO_TEST": "▶  Testar",
		"AUDIO_MUTE": "Silenciar",
		"AUDIO_RESET": "↺  Restaurar Padrões",

		# Ações Gerais
		"BTN_OK": "OK",
		"BTN_APPLY": "Aplicar",
		"BTN_CANCEL": "Cancelar"
	},
	"ja": {
		# メインメニュー
		"MENU_PRESS_ANY_KEY": "いずれかのボタンを押してスタート",
		"MENU_VS": "対戦バトル (VS BATTLE)",
		"MENU_VS_SUB": "最大4人対戦  •  マルチプレイヤー",
		"MENU_TRAINING": "トレーニング (TRAINING)",
		"MENU_TRAINING_SUB": "コンボ練習 & フリープレイ",
		"MENU_LEADERBOARD": "ランキング (LEADERBOARD)",
		"MENU_LEADERBOARD_SUB": "勝利記録 & スコアボード",
		"MENU_OPTIONS": "オプション (SETTINGS)",
		"MENU_OPTIONS_SUB": "サウンド、画面 & コントローラー",
		"MENU_QUIT": "デスクトップへ戻る",
		"MENU_QUIT_SUB": "ゲームを終了する",

		# ナビゲーション & 設定タブ
		"TAB_CONTROLS": "  🎮  操作設定",
		"TAB_AUDIO": "  🔊  サウンド",
		"TAB_LANGUAGE": "  🌐  言語 (Language)",
		"TAB_CREDITS": "  📜  クレジット",
		"TAB_PATCHES": "  🛠️  パッチノート",

		"SETTINGS_TITLE_CONTROLS": "コントローラー設定 — XBOX CONTROLLER (4人対応)",
		"SETTINGS_TITLE_AUDIO": "オーディオミキサー — マスター、ボイス、BGM、効果音",
		"SETTINGS_TITLE_LANGUAGE": "言語設定 — ゲームの表示言語を選択",
		"SETTINGS_TITLE_CREDITS": "クレジット & スペシャルサンクス — 3Dモデル、音楽",
		"SETTINGS_TITLE_PATCHES": "パッチノート — アップデート情報 & バランス調整",

		# 言語パネル
		"LANG_HEADER": "言語選択 / Language Selection",
		"LANG_SUBHEADER": "選択した言語は、ゲーム内の全画面へ即座に反映されます。",
		"LANG_CURRENT": "現在の設定言語:",
		"LANG_SELECT_BTN": "選択する",
		"LANG_ACTIVE_BTN": "✓ 適用中",
		"LANG_PREVIEW_TITLE": "テキストプレビュー",
		"LANG_RESET_SYSTEM": "🔄  システム言語に戻す",

		# ポーズメニュー
		"PAUSE_TITLE": "ポーズ (PAUSE)",
		"PAUSE_RESUME": "再開する",
		"PAUSE_OPTIONS": "設定 / 操作方法",
		"PAUSE_RESTART": "再戦する",
		"PAUSE_MENU": "メインメニューへ",

		# キャラクターセレクト & バトル
		"CHARSEL_TITLE": "ファイター選択",
		"CHARSEL_PRESS_START": "STARTボタンでエントリー",
		"CHARSEL_READY": "準備完了！",
		"STAGE_SELECT": "ステージ選択",
		"FIGHT_START": "ファイト！",
		"VICTORY_TITLE": "勝利！",
		"VICTORY_REMATCH": "もう一度戦う",

		# オーディオ
		"AUDIO_TITLE": "オーディオチャンネル設定",
		"AUDIO_MASTER": "🔊  マスター音量",
		"AUDIO_VOICES": "🗣️  キャラクターボイス",
		"AUDIO_MUSIC": "🎵  BGM & 環境音",
		"AUDIO_SFX": "💥  打撃 & 戦闘効果音",
		"AUDIO_TEST": "▶  試聴",
		"AUDIO_MUTE": "ミュート",
		"AUDIO_RESET": "↺  初期設定に戻す",

		# 一般アクション
		"BTN_OK": "OK",
		"BTN_APPLY": "適用",
		"BTN_CANCEL": "キャンセル"
	}
}

static var current_locale: String = DEFAULT_LOCALE

func _ready() -> void:
	instance = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_translations_to_engine()
	load_language_settings()

## Registra dinámicamente los Translation resources en TranslationServer de Godot.
func _register_translations_to_engine() -> void:
	for loc_code in TRANSLATIONS_DATA.keys():
		var t := Translation.new()
		t.locale = loc_code
		var dict: Dictionary = TRANSLATIONS_DATA[loc_code]
		for key in dict.keys():
			t.add_message(StringName(key), StringName(dict[key]))
		TranslationServer.add_translation(t)

## Cambia el idioma activo, guarda la preferencia y notifica a la UI.
static func set_language(locale: String, save: bool = true) -> void:
	var target: String = locale.to_lower().strip_edges()
	if not TRANSLATIONS_DATA.has(target):
		target = DEFAULT_LOCALE

	current_locale = target
	TranslationServer.set_locale(current_locale)

	if save and instance:
		instance.save_language_settings()

	if instance:
		instance.language_changed.emit(current_locale)

	var eb: Node = Engine.get_main_loop().root.get_node_or_null("Events") if Engine.get_main_loop() else null
	if eb and eb.has_signal("language_changed"):
		eb.emit_signal("language_changed", current_locale)

static func get_current_language() -> String:
	return current_locale

static func get_language_info(locale: String = "") -> Dictionary:
	var loc: String = locale if locale != "" else current_locale
	for item in SUPPORTED_LANGUAGES:
		if item["code"] == loc:
			return item
	return SUPPORTED_LANGUAGES[0]

static func get_supported_languages() -> Array[Dictionary]:
	return SUPPORTED_LANGUAGES

## Traduce una clave con fallback a español y a la clave misma.
static func tr_text(key: String) -> String:
	var dict: Dictionary = TRANSLATIONS_DATA.get(current_locale, TRANSLATIONS_DATA[DEFAULT_LOCALE])
	if dict.has(key):
		return dict[key]
	var fallback_dict: Dictionary = TRANSLATIONS_DATA[DEFAULT_LOCALE]
	if fallback_dict.has(key):
		return fallback_dict[key]
	return key

#region Persistencia en Archivo JSON
func save_language_settings() -> void:
	var file := FileAccess.open(SETTINGS_FILE_PATH, FileAccess.WRITE)
	if file:
		var data := {"locale": current_locale}
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func load_language_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_FILE_PATH):
		# Auto-detectar según el idioma del sistema del usuario
		var sys_lang: String = OS.get_locale_language().to_lower()
		if TRANSLATIONS_DATA.has(sys_lang):
			set_language(sys_lang, false)
		else:
			set_language(DEFAULT_LOCALE, false)
		return

	var file := FileAccess.open(SETTINGS_FILE_PATH, FileAccess.READ)
	if file:
		var text := file.get_as_text()
		file.close()
		var json = JSON.new()
		if json.parse(text) == OK and typeof(json.data) == TYPE_DICTIONARY:
			var saved_loc: String = str(json.data.get("locale", DEFAULT_LOCALE))
			set_language(saved_loc, false)
		else:
			set_language(DEFAULT_LOCALE, false)
#endregion
