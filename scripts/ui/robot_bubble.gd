class_name RobotBubble
extends HBoxContainer
## Le robot conseiller : son portrait et une bulle de texte. Affiche le conseil du niveau,
## puis prévient si la chaîne est bloquée. Un clic sur la bulle la ferme.

@onready var _portrait: TextureRect = $Portrait
@onready var _panel: PanelContainer = $Bubble
@onready var _text: Label = $Bubble/Text


func _ready() -> void:
	hide()


func _on_bubble_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_bubble()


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
