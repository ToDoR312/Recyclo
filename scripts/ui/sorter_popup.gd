class_name SorterPopup
extends Control
## Choix du filtre d'un trieur : une bulle avec un bouton par objet possible dans le
## niveau. S'ouvre au clic sur un trieur posé, se ferme au clic en dehors.

@onready var controller: BuildController = get_node("/root/Game/World/BuildController")

var _level: LevelData
var _bubble: PanelContainer = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	EventBus.level_loaded.connect(func(level: LevelData) -> void: _level = level)
	EventBus.sorter_clicked.connect(open)


func open(sorter: Sorter) -> void:
	close()
	visible = true
	_bubble = UiKit.panel(UiKit.PANEL, 24, 18)
	add_child(_bubble)
	var column := UiKit.vbox(10)
	_bubble.add_child(column)
	column.add_child(UiKit.label("Laisser passer tout droit :", 24, UiKit.TEXT, true))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	column.add_child(grid)
	for item in _level.possible_items():
		var button := JuicyButton.make("", UiKit.AMBER if item == sorter.filter else UiKit.SLOT)
		button.custom_minimum_size = Vector2(92, 92)
		button.click_sound = "select"
		button.pressed.connect(func() -> void:
			controller.set_filter(sorter, item)
			close())
		var picture := UiKit.image(item.icon, 64)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		picture.offset_bottom = -16
		button.add_child(picture)
		grid.add_child(button)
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


func close() -> void:
	if _bubble != null:
		_bubble.queue_free()
		_bubble = null
	visible = false


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		close()
		accept_event()
