class_name Counter
extends Node2D
## Étiquette « image + nombre » des entrées et des sorties (scenes/buildings/counter.tscn).
## LevelOutput en contient une ; LevelInput en crée une par type d'objet.

@export var done_style: StyleBox          ## Fond quand la sortie est remplie.

@onready var _panel: Panel = $Panel
@onready var _icon: TextureRect = $Icon
@onready var _text: Label = $Text
@onready var _normal_style: StyleBox = _panel.get_theme_stylebox("panel")


func set_item(item: ItemData) -> void:
	_icon.texture = item.icon


func set_text(text: String, done := false) -> void:
	_text.text = text
	_text.add_theme_font_size_override("font_size", 32 if text.length() < 4 else 26)
	_panel.add_theme_stylebox_override("panel", done_style if done else _normal_style)
