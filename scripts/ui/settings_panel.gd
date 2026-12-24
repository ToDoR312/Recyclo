class_name SettingsPanel
extends PanelContainer
## ============================================================================
## SettingsPanel : réglages (affichage, son) et touches. Utilisé par le menu
## principal et par la pause. Chaque changement est appliqué et enregistré aussitôt.
## ============================================================================
## CHANGER UNE TOUCHE : clic sur la touche affichée, puis appui sur la nouvelle.
## ============================================================================

signal closed

var _key_buttons: Dictionary[String, JuicyButton] = {}
var _waiting := ""            # Action en attente d'une touche ("" = aucune).


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.box(UiKit.CREAM, 36, 38))
	var column := UiKit.vbox(20)
	add_child(column)
	column.add_child(UiKit.label("Réglages", 48, UiKit.INK, true))
	var pages := UiKit.hbox(60)
	column.add_child(pages)

	var general := UiKit.vbox(16)
	general.custom_minimum_size.x = 420
	pages.add_child(general)
	_add_slider(general, "Musique", "music")
	_add_slider(general, "Effets sonores", "effects")
	_add_switch(general, "Plein écran", "fullscreen")
	_add_switch(general, "Synchronisation verticale", "vsync")
	_add_switch(general, "Secousses de la caméra", "shake")

	var keys := GridContainer.new()
	keys.columns = 2
	keys.add_theme_constant_override("h_separation", 24)
	keys.add_theme_constant_override("v_separation", 10)
	pages.add_child(keys)
	for action: String in SaveManager.ACTIONS:
		var text := UiKit.label(SaveManager.ACTIONS[action].label, 24)
		text.custom_minimum_size.x = 210
		keys.add_child(text)
		var button := JuicyButton.make("", UiKit.SAND, 22)
		button.custom_minimum_size = Vector2(190, 52)
		button.tilt = 0.0
		button.pressed.connect(_wait_for.bind(action))
		keys.add_child(button)
		_key_buttons[action] = button

	var bottom := UiKit.hbox(18)
	column.add_child(bottom)
	var back := JuicyButton.make("Retour", UiKit.GREEN, 32)
	back.pressed.connect(func() -> void:
		_stop_waiting()
		closed.emit())
	bottom.add_child(back)
	var defaults := JuicyButton.make("Touches par défaut", UiKit.INK, 24)
	defaults.pressed.connect(func() -> void:
		SaveManager.reset_keys()
		_stop_waiting())
	bottom.add_child(defaults)
	_stop_waiting()


func _add_slider(parent: Control, text: String, setting: String) -> void:
	parent.add_child(UiKit.label(text, 24))
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = SaveManager.get_setting(setting)
	slider.custom_minimum_size.y = 34
	slider.focus_mode = Control.FOCUS_NONE
	slider.value_changed.connect(func(value: float) -> void:
		SaveManager.set_setting(setting, value)
		Sfx.play("hover", 0.8 + value * 0.6))
	parent.add_child(slider)


# Interrupteur : un bouton vert « Oui » ou gris « Non ».
func _add_switch(parent: Control, text: String, setting: String) -> void:
	var row := UiKit.hbox(10)
	var caption := UiKit.label(text, 24)
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(caption)
	var button := JuicyButton.make("", UiKit.GREEN, 22)
	button.custom_minimum_size = Vector2(96, 52)
	var refresh := func() -> void:
		var on: bool = SaveManager.get_setting(setting)
		button.text = "Oui" if on else "Non"
		button.set_color(UiKit.GREEN if on else UiKit.MUTED)
	button.pressed.connect(func() -> void:
		SaveManager.set_setting(setting, not SaveManager.get_setting(setting))
		refresh.call())
	refresh.call()
	row.add_child(button)
	parent.add_child(row)


# _input passe AVANT les boutons et le jeu : la touche capturée n'a aucun autre effet.
func _input(event: InputEvent) -> void:
	if _waiting == "" or not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		SaveManager.set_key(_waiting, event.keycode)
		Sfx.play("select")
		_stop_waiting()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_stop_waiting()


func _wait_for(action: String) -> void:
	_stop_waiting()
	_waiting = action
	_key_buttons[action].text = "Appuie…"
	_key_buttons[action].set_color(UiKit.AMBER)


func _stop_waiting() -> void:
	_waiting = ""
	for action in _key_buttons:
		_key_buttons[action].text = SaveManager.get_key_name(action)
		_key_buttons[action].set_color(UiKit.SAND)
