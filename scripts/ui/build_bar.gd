class_name BuildBar
extends PanelContainer
## ============================================================================
## BuildBar : barre de construction, en bas de l'écran.
## ============================================================================
## Un bouton illustré par bâtiment autorisé dans le niveau. Au-delà de ONE_ROW bâtiments,
## les boutons passent sur deux rangées, plus petits. Les 9 premiers ont un raccourci
## (touches 1 à 9, rangée du haut du clavier, AZERTY compris). Le survol affiche la
## fiche du bâtiment. La barre glisse hors de l'écran pendant la simulation.
## ============================================================================

const BUTTON: PackedScene = preload("res://scenes/ui/components/build_button.tscn")
const ONE_ROW := 10          ## Nombre de bâtiments qui tiennent sur une rangée.
const SMALL_SIDE := 78.0     ## Côté des boutons sur deux rangées.
const GAP := 8               ## Écart entre deux petits boutons.
const CARD: PackedScene = preload("res://scenes/ui/building_card.tscn")

var _buttons: Dictionary[BuildingData, JuicyButton] = {}
var _order: Array[BuildingData] = []
var _card: BuildingCard = null
var _enabled := true

@onready var _row: GridContainer = $Row


func _ready() -> void:
	EventBus.level_loaded.connect(_on_level_loaded)
	EventBus.building_selected.connect(_on_building_selected)
	EventBus.phase_changed.connect(_on_phase_changed)


## Hauteur ajoutée à l'écran par la seconde rangée (lue par la caméra pour cadrer le niveau).
static func extra_height(count: int) -> float:
	return 0.0 if count <= ONE_ROW else SMALL_SIDE * 2.0 + GAP - 112.0


func _on_level_loaded(level: LevelData) -> void:
	var count := level.available_buildings.size()
	var small := count > ONE_ROW
	_row.columns = ceili(count / 2.0) if small else count
	if small:
		_row.add_theme_constant_override("h_separation", GAP)
		_row.add_theme_constant_override("v_separation", GAP)
	for data in level.available_buildings:
		var button: JuicyButton = BUTTON.instantiate()
		button.get_node("Picture").texture = data.icon
		button.get_node("Number").text = str(_order.size() + 1) if _order.size() < 9 else ""
		if small:
			button.custom_minimum_size = Vector2(SMALL_SIDE, SMALL_SIDE)
		button.pressed.connect(_on_pressed.bind(data))
		button.mouse_entered.connect(_show_card.bind(data, button))
		button.mouse_exited.connect(_hide_card)
		_row.add_child(button)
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
		_buttons[other].set_color(UiKit.AMBER if other == data else UiKit.SLOT)
	if data != null and _buttons.has(data):
		_buttons[data].kick(2.0)


func _on_phase_changed(phase: int) -> void:
	_enabled = phase == EventBus.Phase.BUILD
	_hide_card()
	# On déplace la barre en dehors de l'écran sans changer ses ancres.
	var tween := create_tween().set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT if _enabled else Tween.EASE_IN)
	tween.tween_property(self, "slide_y", 0.0 if _enabled else 320.0, 0.4)


## Décalage vertical animé, appliqué par-dessus la position calculée par les ancres.
var slide_y := 0.0:
	set(value):
		position.y += value - slide_y
		slide_y = value


func _show_card(data: BuildingData, button: JuicyButton) -> void:
	_hide_card()
	_card = CARD.instantiate()
	get_parent().add_child(_card)
	_card.setup(data)
	_card.reset_size()
	var x := button.global_position.x + button.size.x / 2.0 - _card.size.x / 2.0
	x = clampf(x, 20.0, get_viewport_rect().size.x - _card.size.x - 20.0)
	_card.position = Vector2(x, global_position.y - _card.size.y - 26.0)
	UiKit.pop_in(_card, 0.0, 0.85)


func _hide_card() -> void:
	if _card != null:
		_card.queue_free()
		_card = null
