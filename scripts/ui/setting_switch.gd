@tool
class_name SettingSwitch
extends HBoxContainer
## Un réglage oui / non : texte et bouton (scenes/ui/components/setting_switch.tscn).

@export var caption := "Réglage":        ## Texte affiché.
	set(value):
		caption = value
		if is_node_ready():
			$Caption.text = value
@export var setting := ""                ## Nom du réglage dans SaveManager ("vsync"...).

@onready var _button: JuicyButton = $Button


func _ready() -> void:
	$Caption.text = caption
	if not Engine.is_editor_hint():
		_refresh()


func _on_pressed() -> void:
	SaveManager.set_setting(setting, not SaveManager.get_setting(setting))
	_refresh()


# Bouton vert « Oui » ou sombre « Non ».
func _refresh() -> void:
	var on: bool = SaveManager.get_setting(setting)
	_button.text = "Oui" if on else "Non"
	_button.set_color(UiKit.GREEN if on else UiKit.INK)
