@tool
class_name KeyRow
extends HBoxContainer
## Une touche réglable : texte et bouton (scenes/ui/components/key_row.tscn).
## La ligne signale le clic ; c'est SettingsPanel qui attend et enregistre la touche.

signal change_requested(row: KeyRow)

@export var caption := "Action":         ## Texte affiché.
	set(value):
		caption = value
		if is_node_ready():
			$Caption.text = value
@export var action := ""                 ## Action de SaveManager.ACTIONS.

@onready var _button: JuicyButton = $Button


func _ready() -> void:
	$Caption.text = caption


## `waiting` : on attend l'appui sur la nouvelle touche.
func refresh(waiting: bool) -> void:
	_button.text = "Appuie…" if waiting else SaveManager.get_key_name(action)
	_button.set_color(UiKit.AMBER if waiting else UiKit.SLOT)


func _on_pressed() -> void:
	change_requested.emit(self)
