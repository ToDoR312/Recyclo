class_name SorterPopup
extends Control
## Choix du filtre d'un trieur : une bulle avec un bouton par objet possible dans le
## niveau. S'ouvre au clic sur un trieur posé, se ferme au clic en dehors.

const ITEM_BUTTON: PackedScene = preload("res://scenes/ui/components/item_button.tscn")

@onready var controller: BuildController = get_node("/root/Game/World/BuildController")

var _level: LevelData

@onready var _bubble: PanelContainer = $Bubble
@onready var _items: GridContainer = %Items
@onready var _right_title: Label = %RightTitle      # Visibles pour un trieur double seulement.
@onready var _right_items: GridContainer = %RightItems


func _ready() -> void:
	hide()
	EventBus.level_loaded.connect(func(level: LevelData) -> void: _level = level)
	EventBus.sorter_clicked.connect(open)


func open(sorter: Sorter) -> void:
	show()
	var double := sorter is DoubleSorter
	_right_title.visible = double
	_right_items.visible = double
	_fill(_items, sorter, false)
	if double:
		_fill(_right_items, sorter, true)
	_bubble.reset_size()
	# Position du trieur à l'écran, bulle au-dessus (ou en dessous s'il n'y a pas la place).
	var screen := sorter.get_global_transform_with_canvas().origin
	var pos := screen - Vector2(_bubble.size.x / 2.0, _bubble.size.y + 70.0)
	if pos.y < 20.0:
		pos.y = screen.y + 70.0
	pos.x = clampf(pos.x, 20.0, size.x - _bubble.size.x - 20.0)
	pos.y = clampf(pos.y, 20.0, maxf(20.0, size.y - _bubble.size.y - 20.0))
	_bubble.position = pos
	UiKit.pop_in(_bubble)
	Sfx.play("popup")


# Un bouton par objet possible. `right` : second filtre d'un trieur double.
func _fill(row: GridContainer, sorter: Sorter, right: bool) -> void:
	for old in row.get_children():
		row.remove_child(old)
		old.queue_free()
	var items := _level.possible_items()
	var many := items.size() > 12
	row.columns = 9 if many else 4
	var current: ItemData = (sorter as DoubleSorter).filter_right if right else sorter.filter
	for item in items:
		var button: JuicyButton = ITEM_BUTTON.instantiate()
		button.get_node("Picture").texture = item.icon
		button.tooltip_text = item.display_name
		if many:
			button.custom_minimum_size = Vector2(72, 72)
		button.base_color = UiKit.AMBER if item == current else UiKit.SLOT
		button.pressed.connect(_choose.bind(sorter, item, right))
		row.add_child(button)


# Trieur simple : un clic suffit. Trieur double : la bulle reste ouverte pour le second choix.
func _choose(sorter: Sorter, item: ItemData, right: bool) -> void:
	controller.set_filter(sorter, item, right)
	if not sorter is DoubleSorter:
		hide()
		return
	_repaint(_items, sorter.filter)
	_repaint(_right_items, (sorter as DoubleSorter).filter_right)


func _repaint(row: GridContainer, chosen: ItemData) -> void:
	var items := _level.possible_items()
	for i in items.size():
		row.get_child(i).set_color(UiKit.AMBER if items[i] == chosen else UiKit.SLOT)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide()
		accept_event()
