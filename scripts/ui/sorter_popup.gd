class_name SorterPopup
extends Control
## Choix du filtre d'un trieur : une bulle avec un bouton par objet possible dans le
## niveau. S'ouvre au clic sur un trieur posé, se ferme au clic en dehors.

const ITEM_BUTTON: PackedScene = preload("res://scenes/ui/components/item_button.tscn")

@onready var controller: BuildController = get_node("/root/Game/World/BuildController")

var _level: LevelData

@onready var _bubble: PanelContainer = $Bubble
@onready var _items: GridContainer = %Items


func _ready() -> void:
	hide()
	EventBus.level_loaded.connect(func(level: LevelData) -> void: _level = level)
	EventBus.sorter_clicked.connect(open)


func open(sorter: Sorter) -> void:
	show()
	for old in _items.get_children():
		_items.remove_child(old)
		old.queue_free()
	for item in _level.possible_items():
		var button: JuicyButton = ITEM_BUTTON.instantiate()
		button.get_node("Picture").texture = item.icon
		button.base_color = UiKit.AMBER if item == sorter.filter else UiKit.SLOT
		button.pressed.connect(func() -> void:
			controller.set_filter(sorter, item)
			hide())
		_items.add_child(button)
	_bubble.reset_size()
	# Position du trieur à l'écran, bulle au-dessus (ou en dessous s'il n'y a pas la place).
	var screen := sorter.get_global_transform_with_canvas().origin
	var pos := screen - Vector2(_bubble.size.x / 2.0, _bubble.size.y + 70.0)
	if pos.y < 20.0:
		pos.y = screen.y + 70.0
	pos.x = clampf(pos.x, 20.0, size.x - _bubble.size.x - 20.0)
	_bubble.position = pos
	UiKit.pop_in(_bubble)
	Sfx.play("popup")


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide()
		accept_event()
