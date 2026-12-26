extends Node
## ============================================================================
## SaveManager (autoload) : sauvegarde, réglages et touches.
## ============================================================================
## Un seul fichier texte, user://save.cfg (sous Windows :
## %APPDATA%\Godot\app_userdata\Recyclo\save.cfg), en quatre sections :
##   [stars]    étoiles par niveau         [best]  record de cases par niveau
##   [layouts]  construction par niveau    [settings] / [keys]  réglages et touches
## Un niveau est désigné par son fichier (ex. "level_01"), suivi de sa révision si
## son plan a changé (ex. "level_03_r2") : un ancien score ne compte pas pour un
## nouveau plan.
## ============================================================================

const SAVE_PATH := "user://save.cfg"
const LEVELS_TO_UNLOCK := 4       ## Niveaux à réussir (sur 5) pour ouvrir le chapitre suivant.

## Émis quand une touche change (l'interface met à jour ses rappels).
signal bindings_changed

## Actions réglables et touche par défaut. Leur texte est dans settings_panel.tscn (KeyRow).
const ACTIONS := {
	"rotate_building": KEY_R,
	"pick_building": KEY_A,
	"toggle_run": KEY_SPACE,
	"cancel": KEY_ESCAPE,
	"camera_up": KEY_UP,
	"camera_down": KEY_DOWN,
	"camera_left": KEY_LEFT,
	"camera_right": KEY_RIGHT,
}

## Noms français des touches (Godot les donne en anglais).
const KEY_NAMES := {
	"Escape": "Échap", "Space": "Espace", "Enter": "Entrée", "Shift": "Maj",
	"Up": "Haut", "Down": "Bas", "Left": "Gauche", "Right": "Droite",
}

const DEFAULT_SETTINGS := {
	"fullscreen": false, "vsync": true, "shake": true,
	"music": 0.6, "effects": 0.8, "speed": 1,
	"language": "",               # "fr", "en", ou vide = langue du système
}

var _file := ConfigFile.new()


func _ready() -> void:
	_file.load(SAVE_PATH)       # échoue sans gravité au premier lancement
	_apply_language()
	_apply_keys()
	_apply_window()


## --- Progression ------------------------------------------------------------------

func level_key(level: LevelData) -> String:
	var key := level.resource_path.get_file().get_basename()
	return key if level.revision == 1 else "%s_r%d" % [key, level.revision]

## Étoiles obtenues (0 = niveau jamais réussi).
func get_stars(level: LevelData) -> int:
	return _file.get_value("stars", level_key(level), 0)

## Plus petit nombre de cases utilisé (0 = aucun record).
func get_best(level: LevelData) -> int:
	return _file.get_value("best", level_key(level), 0)

## Enregistre un résultat, sans jamais remplacer un meilleur score.
func record_result(level: LevelData, stars: int, cells: int) -> void:
	var key := level_key(level)
	_file.set_value("stars", key, maxi(stars, get_stars(level)))
	var best := get_best(level)
	_file.set_value("best", key, cells if best == 0 else mini(cells, best))
	_write()

## Un chapitre est ouvert si LEVELS_TO_UNLOCK niveaux du précédent sont réussis.
func is_chapter_unlocked(chapter: int, levels: Array[LevelData]) -> bool:
	return chapter <= 1 or count_done(chapter - 1, levels) >= LEVELS_TO_UNLOCK

func count_done(chapter: int, levels: Array[LevelData]) -> int:
	var done := 0
	for level in levels:
		if level.chapter == chapter and get_stars(level) > 0:
			done += 1
	return done

func get_layout(level: LevelData) -> Array:
	return _file.get_value("layouts", level_key(level), [])

func save_layout(level: LevelData, layout: Array) -> void:
	_file.set_value("layouts", level_key(level), layout)
	_write()

## Efface la progression ; les réglages et les touches sont conservés.
func reset_progress() -> void:
	for section in ["stars", "best", "layouts"]:
		if _file.has_section(section):
			_file.erase_section(section)
	_write()


## --- Réglages ------------------------------------------------------------------------

func get_setting(setting: String) -> Variant:
	return _file.get_value("settings", setting, DEFAULT_SETTINGS[setting])

func set_setting(setting: String, value: Variant) -> void:
	_file.set_value("settings", setting, value)
	_write()
	if setting in ["fullscreen", "vsync"]:
		_apply_window.call_deferred()     # après la fin du clic en cours
	elif setting in ["music", "effects"]:
		Sfx.apply_volumes()
	elif setting == "language":
		_apply_language()

## Langue affichée : "fr" ou "en". Sans choix du joueur : celle du système si c'est le
## français, sinon l'anglais.
func get_language() -> String:
	var language: String = get_setting("language")
	if language == "":
		language = "fr" if OS.get_locale_language() == "fr" else "en"
	return language

# Les textes du jeu sont écrits en français ; locale/en.po donne leur traduction. Changer
# la langue met à jour aussitôt tous les textes affichés.
func _apply_language() -> void:
	TranslationServer.set_locale(get_language())

func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if get_setting("vsync") else DisplayServer.VSYNC_DISABLED)
	if Engine.is_embedded_in_editor():    # la fenêtre appartient alors à l'éditeur
		return
	get_window().mode = Window.MODE_FULLSCREEN if get_setting("fullscreen") else Window.MODE_MAXIMIZED


## --- Touches ---------------------------------------------------------------------------

func get_key(action: String) -> int:
	return _file.get_value("keys", action, ACTIONS[action])

func get_key_name(action: String) -> String:
	# Nom selon la disposition du clavier (AZERTY compris).
	var text := OS.get_keycode_string(get_key(action))
	return KEY_NAMES.get(text, text) if get_language() == "fr" else text

## Si une autre action utilisait déjà cette touche, les deux sont échangées.
func set_key(action: String, keycode: int) -> void:
	for other: String in ACTIONS:
		if other != action and get_key(other) == keycode:
			_file.set_value("keys", other, get_key(action))
	_file.set_value("keys", action, keycode)
	_write()
	_apply_keys()
	bindings_changed.emit()

func reset_keys() -> void:
	if _file.has_section("keys"):
		_file.erase_section("keys")
	_write()
	_apply_keys()
	bindings_changed.emit()

func _apply_keys() -> void:
	for action: String in ACTIONS:
		_bind(action, get_key(action))
	_bind("undo", KEY_Z, true)            # raccourcis fixes
	_bind("redo", KEY_Y, true)

func _bind(action: String, keycode: int, ctrl := false) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	InputMap.action_erase_events(action)
	var event := InputEventKey.new()
	event.keycode = keycode as Key
	event.ctrl_pressed = ctrl
	InputMap.action_add_event(action, event)

func _write() -> void:
	_file.save(SAVE_PATH)
