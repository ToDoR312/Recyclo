@tool
class_name SettingSlider
extends VBoxContainer
## Un réglage de volume : texte et curseur (scenes/ui/components/setting_slider.tscn).
## Dans SettingsPanel, `caption` et `setting` se règlent dans l'inspecteur.

@export var caption := "Réglage":        ## Texte affiché.
	set(value):
		caption = value
		if is_node_ready():
			$Caption.text = value
@export var setting := ""                ## Nom du réglage dans SaveManager ("music"...).


func _ready() -> void:
	$Caption.text = caption
	if not Engine.is_editor_hint():
		$Slider.set_value_no_signal(SaveManager.get_setting(setting))


func _on_value_changed(value: float) -> void:
	if Engine.is_editor_hint():
		return
	SaveManager.set_setting(setting, value)
	Sfx.play("hover", 0.8 + value * 0.6, -4.0)
