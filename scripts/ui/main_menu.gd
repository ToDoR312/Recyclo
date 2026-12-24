extends Control
## Écran titre (scenes/main_menu.tscn) : illustration, logo animé, Jouer / Réglages /
## Quitter. Les boutons sont reliés aux fonctions _on_... dans l'éditeur (onglet
## Nœud > Signaux).

@onready var _logo: TextureRect = $Logo
@onready var _buttons: VBoxContainer = $Buttons
@onready var _settings: SettingsPanel = $Center/SettingsPanel


func _ready() -> void:
	_settings.hide()
	await get_tree().process_frame          # la taille des boutons est connue après une image
	UiKit.pop_in(_logo, 0.15, 0.4)
	for i in _buttons.get_child_count():
		UiKit.pop_in(_buttons.get_child(i), 0.35 + 0.1 * i)


func _on_play_pressed() -> void:
	Transition.go("res://scenes/level_select.tscn")


func _on_settings_pressed() -> void:
	_show_settings(true)


func _on_settings_closed() -> void:
	_show_settings(false)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _show_settings(on: bool) -> void:
	_settings.visible = on
	_buttons.visible = not on
	_logo.visible = not on
	if on:
		UiKit.pop_in(_settings, 0.0, 0.85)


## Le logo flotte doucement.
func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	_logo.rotation = sin(t * 0.9) * 0.012
	_logo.position.y = 80.0 + sin(t * 1.4) * 6.0
