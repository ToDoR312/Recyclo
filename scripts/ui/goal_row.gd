class_name GoalRow
extends HBoxContainer
## Un objectif du niveau : image, nom et compteur (scenes/ui/components/goal_row.tscn).
## GameUI en crée une par sortie du niveau.

@onready var _icon: TextureRect = $Icon
@onready var _count: Label = $Count


func setup(terminal: LevelTerminal) -> void:
	_icon.texture = terminal.items[0].icon
	$ItemName.text = terminal.items[0].display_name
	_count.text = "0 / %d" % terminal.counts[0]


func set_progress(output: LevelOutput) -> void:
	_count.text = "%d / %d" % [output.delivered, output.required]
	_count.add_theme_color_override("font_color", UiKit.GREEN.lightened(0.25) if output.is_complete() else UiKit.TEXT)
	if output.delivered > 0:                  # l'image rebondit à chaque livraison
		_icon.pivot_offset = _icon.size / 2.0
		_icon.scale = Vector2(1.4, 1.4)
		_icon.create_tween().tween_property(_icon, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
