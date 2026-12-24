class_name PauseMenu
extends CanvasLayer
## Menu de pause (Échap ou bouton). Met tout le jeu en pause (get_tree().paused) ;
## son process_mode ALWAYS lui permet de réagir quand même.
## Doit rester le PREMIER enfant de Game : Godot propose les touches aux derniers
## nœuds d'abord, BuildController peut donc consommer Échap avant lui.

@onready var _menu: PanelContainer = %Menu
@onready var _settings: SettingsPanel = %SettingsPanel


func _ready() -> void:
	hide()


func open() -> void:
	visible = true
	get_tree().paused = true
	_show_settings(false)
	Sfx.play("popup")


func close() -> void:
	visible = false
	get_tree().paused = false


func _show_settings(on: bool) -> void:
	_settings.visible = on
	_menu.visible = not on
	UiKit.pop_in(_settings if on else _menu, 0.0, 0.85)


func _on_resume_pressed() -> void:
	close()


func _on_settings_pressed() -> void:
	_show_settings(true)


func _on_settings_closed() -> void:
	_show_settings(false)


func _on_levels_pressed() -> void:
	Transition.go("res://scenes/level_select.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
