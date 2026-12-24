class_name RobotBubble
extends HBoxContainer
## Le robot conseiller : son portrait et une bulle de texte. Affiche le conseil du niveau,
## puis prévient si la chaîne est bloquée. Un clic sur la bulle la ferme.

var _portrait := UiKit.image(preload("res://assets/sprites/items/robot.png"), 130)
var _panel := UiKit.panel(Color.WHITE, 24, 18)
var _text := UiKit.label("", 24)


func _ready() -> void:
	add_theme_constant_override("separation", 4)
	alignment = BoxContainer.ALIGNMENT_BEGIN
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_END
	add_child(_portrait)
	_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	add_child(_panel)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 330
	_panel.add_child(_text)
	_panel.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			hide_bubble())
	visible = false


func say(message: String) -> void:
	if message == "":
		return
	_text.text = message
	visible = true
	await get_tree().process_frame          # la taille de la bulle est connue après une image
	UiKit.pop_in(_panel, 0.1)
	UiKit.pop_in(_portrait)
	Sfx.play("robot")


func hide_bubble() -> void:
	visible = false


## Le robot se dandine tant qu'il parle.
func _process(_delta: float) -> void:
	if visible:
		_portrait.pivot_offset = Vector2(_portrait.size.x / 2.0, _portrait.size.y)
		_portrait.rotation = sin(Time.get_ticks_msec() / 260.0) * 0.05
