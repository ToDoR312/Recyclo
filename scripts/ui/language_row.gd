class_name LanguageRow
extends HBoxContainer
## Choix de la langue : un bouton par langue (scenes/ui/components/language_row.tscn).
## Le bouton de la langue active est vert. L'enregistrement et l'application sont faits
## par SaveManager ; les traductions sont dans locale/en.po.

@onready var _buttons := {"fr": $French, "en": $English}


func _ready() -> void:
	_refresh()


# `language` : valeur donnée dans l'éditeur, à la connexion du signal (Extra Call Arguments).
func _on_language_pressed(language: String) -> void:
	SaveManager.set_setting("language", language)
	_refresh()


func _refresh() -> void:
	for language: String in _buttons:
		_buttons[language].set_color(UiKit.GREEN if language == SaveManager.get_language() else UiKit.SLOT)
