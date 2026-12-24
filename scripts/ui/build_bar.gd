class_name BuildBar
extends PanelContainer
## ============================================================================
## BuildBar : barre de construction, en bas de l'écran.
## ============================================================================
## Un bouton illustré par bâtiment autorisé dans le niveau, avec son raccourci
## (touches 1 à 9, rangée du haut du clavier, AZERTY compris). Le survol affiche la
## fiche du bâtiment. La barre glisse hors de l'écran pendant la simulation.
## ============================================================================

const SIDE := 112.0      ## Côté d'un bouton.

var _buttons: Dictionary[BuildingData, JuicyButton] = {}
var _order: Array[BuildingData] = []
var _row := UiKit.hbox(14)
var _card: BuildingCard = null
var _enabled := true


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.box(UiKit.INK, 30, 16))
	add_child(_row)
	EventBus.level_loaded.connect(_on_level_loaded)
	EventBus.building_selected.connect(_on_building_selected)
	EventBus.phase_changed.connect(_on_phase_changed)


func _on_level_loaded(level: LevelData) -> void:
	for data in level.available_buildings:
		var button := JuicyButton.make("", UiKit.CREAM)
		button.custom_minimum_size = Vector2(SIDE, SIDE)
		button.click_sound = "select"
		button.pressed.connect(_on_pressed.bind(data))
		button.mouse_entered.connect(_show_card.bind(data, button))
		button.mouse_exited.connect(_hide_card)
		_row.add_child(button)
		var picture := UiKit.image(data.icon, SIDE - 26)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		picture.offset_bottom = -14
		button.add_child(picture)
		var number := UiKit.label(str(_order.size() + 1), 20, UiKit.MUTED, true)
		number.position = Vector2(11, 4)
		button.add_child(number)
		_buttons[data] = button
		_order.append(data)


func _on_pressed(data: BuildingData) -> void:
	# Recliquer sur le bâtiment tenu le repose.
	var is_held := _buttons[data].base_color == UiKit.AMBER
	EventBus.building_selected.emit(null if is_held else data)


# Touches 1 à 9. physical_keycode = position de la touche : sur un clavier AZERTY,
# pas besoin de maintenir Maj.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not _enabled or key == null or not key.pressed or key.echo:
		return
	var index := key.physical_keycode - KEY_1
	if index < 0 or index > 8:
		index = key.keycode - KEY_KP_1
	if index >= 0 and index < _order.size() and index <= 8:
		_buttons[_order[index]].kick(3.0)
		Sfx.play("select")
		_on_pressed(_order[index])


func _on_building_selected(data: BuildingData) -> void:
	for other in _buttons:
		_buttons[other].set_color(UiKit.AMBER if other == data else UiKit.CREAM)
	if data != null and _buttons.has(data):
		_buttons[data].kick(2.0)


func _on_phase_changed(phase: int) -> void:
	_enabled = phase == EventBus.Phase.BUILD
	_hide_card()
	# On déplace la barre en dehors de l'écran sans changer ses ancres.
	var tween := create_tween().set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT if _enabled else Tween.EASE_IN)
	tween.tween_property(self, "slide_y", 0.0 if _enabled else 220.0, 0.4)


## Décalage vertical animé, appliqué par-dessus la position calculée par les ancres.
var slide_y := 0.0:
	set(value):
		position.y += value - slide_y
		slide_y = value


func _show_card(data: BuildingData, button: JuicyButton) -> void:
	_hide_card()
	_card = BuildingCard.make(data)
	get_parent().add_child(_card)
	_card.reset_size()
	var x := button.global_position.x + button.size.x / 2.0 - _card.size.x / 2.0
	x = clampf(x, 20.0, get_viewport_rect().size.x - _card.size.x - 20.0)
	_card.position = Vector2(x, global_position.y - _card.size.y - 26.0)
	UiKit.pop_in(_card, 0.0, 0.85)


func _hide_card() -> void:
	if _card != null:
		_card.queue_free()
		_card = null
