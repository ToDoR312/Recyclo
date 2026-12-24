@tool
class_name LevelCard
extends JuicyButton
## Carte d'un niveau (scenes/ui/components/level_card.tscn) : numéro, plan miniature,
## nom et étoiles. Si le chapitre est fermé, un cadenas remplace le plan.

var _level: LevelData


## Appelée par LevelSelect, après l'ajout à la scène.
func setup(level: LevelData, unlocked: bool, color: Color) -> void:
	_level = level
	disabled = not unlocked
	$Column/Number.text = str(level.order)
	$Column/Number.add_theme_color_override("font_color", color.lightened(0.2))
	$Column/Preview.visible = unlocked
	$Column/Preview.level = level
	$Column/LockHolder.visible = not unlocked
	$Column/Title.text = level.display_name
	for i in 3:
		$Column/Stars.get_child(i).texture = UiKit.star(i < SaveManager.get_stars(level))
	pressed.connect(_open_level)


func _open_level() -> void:
	EventBus.selected_level = _level
	Transition.go("res://scenes/game.tscn")
