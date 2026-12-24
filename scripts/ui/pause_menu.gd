class_name PauseMenu
extends CanvasLayer
## Menu de pause (Échap ou bouton). Met tout le jeu en pause (get_tree().paused) ;
## son process_mode ALWAYS lui permet de réagir quand même.
## Doit rester le PREMIER enfant de Game : Godot propose les touches aux derniers
## nœuds d'abord, BuildController peut donc consommer Échap avant lui.

var _center := CenterContainer.new()
var _menu := UiKit.panel(UiKit.PANEL, 36, 40)
var _settings := SettingsPanel.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	visible = false
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiKit.theme()
	add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.14, 0.14, 0.72)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_center)

	_center.add_child(_menu)
	var column := UiKit.vbox(18)
	column.custom_minimum_size.x = 380
	_menu.add_child(column)
	var title := UiKit.label("Pause", 56, UiKit.TEXT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	_add_button(column, "Reprendre", UiKit.GREEN, "play", close)
	_add_button(column, "Réglages", UiKit.BLUE, "gear", _show_settings.bind(true))
	_add_button(column, "Niveaux", UiKit.SLOT, "grid", Transition.go.bind("res://scenes/level_select.tscn"))
	_add_button(column, "Quitter le jeu", UiKit.RED, "exit", func() -> void: get_tree().quit())
	_center.add_child(_settings)
	_settings.closed.connect(_show_settings.bind(false))


func _add_button(parent: Control, text: String, color: Color, icon_name: String, action: Callable) -> void:
	var button := JuicyButton.make(text, color, 34, icon_name)
	button.pressed.connect(action)
	parent.add_child(button)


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


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
