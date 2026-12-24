extends Control
## Écran titre : illustration Blender, logo animé, Jouer / Réglages / Quitter.

var _logo := TextureRect.new()
var _buttons := UiKit.vbox(20)
var _settings := SettingsPanel.new()


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var background := TextureRect.new()
	background.texture = preload("res://assets/ui/title.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	_logo.texture = preload("res://assets/ui/logo.png")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.position = Vector2(70, 80)
	_logo.size = Vector2(820, 300)
	_logo.pivot_offset = _logo.size / 2.0
	add_child(_logo)

	_buttons.position = Vector2(130, 470)
	add_child(_buttons)
	_add_button("Jouer", UiKit.GREEN, 52, "play", Transition.go.bind("res://scenes/level_select.tscn"))
	_add_button("Réglages", UiKit.BLUE, 34, "gear", _show_settings.bind(true))
	_add_button("Quitter", UiKit.INK, 34, "exit", func() -> void: get_tree().quit())

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.add_child(_settings)
	_settings.visible = false
	_settings.closed.connect(_show_settings.bind(false))

	await get_tree().process_frame
	UiKit.pop_in(_logo, 0.15, 0.4)
	for i in _buttons.get_child_count():
		UiKit.pop_in(_buttons.get_child(i), 0.35 + 0.1 * i)


func _add_button(text: String, color: Color, font_size: int, icon_name: String, action: Callable) -> void:
	var button := JuicyButton.make(text, color, font_size, icon_name)
	button.custom_minimum_size = Vector2(380, 0)
	button.pressed.connect(action)
	_buttons.add_child(button)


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
