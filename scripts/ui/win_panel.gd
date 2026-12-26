class_name WinPanel
extends Control
## ============================================================================
## WinPanel : écran de réussite. Étoiles une à une, confettis, niveau suivant.
## ============================================================================
## SCÈNE : scenes/ui/win_panel.tscn
##   ConfettiLeft, ConfettiRight   canons à confettis, dans les coins bas
##   Slot1 à Slot3                 étoile grise ; Star (dorée) tombe dessus, puis Sparks
## ============================================================================

@onready var _shade: ColorRect = $Shade
@onready var _center: CenterContainer = $Center
@onready var _panel: PanelContainer = %Panel

var _following: LevelData = null         # Niveau suivant (null = aucun ou chapitre fermé).


func _ready() -> void:
	hide()
	EventBus.level_completed.connect(_show_result)
	EventBus.phase_changed.connect(func(phase: int) -> void:
		if phase == EventBus.Phase.BUILD:
			hide())


func _show_result(stars: int, cells: int) -> void:
	Sfx.play("win")
	show()                       # bloque les clics ; seuls les confettis sont visibles
	_center.hide()
	_shade.modulate.a = 0.0
	$ConfettiLeft.position = Vector2(0, size.y)
	$ConfettiRight.position = size
	$ConfettiLeft.restart()
	$ConfettiRight.restart()
	# On laisse voir la dernière livraison avant d'ouvrir le panneau.
	await get_tree().create_timer(0.9).timeout
	if not visible:              # le joueur est déjà revenu à la construction
		return
	create_tween().tween_property(_shade, "modulate:a", 1.0, 0.25)
	_fill_panel(stars, cells)
	_panel.modulate.a = 0.0
	_center.show()
	await get_tree().process_frame          # la taille du panneau est connue après une image
	UiKit.pop_in(_panel)
	Sfx.play("popup")
	await get_tree().create_timer(0.35).timeout
	for i in stars:
		if not visible:          # le joueur a déjà quitté l'écran
			return
		_land_star(%Stars.get_child(i), i)
		await get_tree().create_timer(0.32).timeout


func _fill_panel(stars: int, cells: int) -> void:
	var levels := DataLoader.load_levels()
	var level := EventBus.selected_level if EventBus.selected_level != null else levels[0]
	for slot in %Stars.get_children():
		slot.get_node("Star").hide()
	%Summary.text = tr("%d cases occupées   ·   record : %d") % [cells, SaveManager.get_best(level)]
	%Hint.visible = stars < 3
	if stars == 2:
		%Hint.text = tr("3 étoiles : %d cases ou moins") % level.three_star_cells
	elif stars == 1:
		%Hint.text = tr("2 étoiles : %d cases ou moins") % level.two_star_cells
	_following = _next_level(level, levels)
	%Next.visible = _following != null


# Une étoile tombe sur son emplacement, de plus en plus aiguë.
func _land_star(slot: TextureRect, index: int) -> void:
	var star: TextureRect = slot.get_node("Star")
	star.show()
	star.scale = Vector2(2.6, 2.6)
	star.rotation = -0.7
	star.modulate.a = 0.0
	var tween := star.create_tween()
	tween.tween_property(star, "modulate:a", 1.0, 0.06)
	tween.parallel().tween_property(star, "scale", Vector2(0.85, 0.85), 0.16).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(star, "rotation", 0.0, 0.16)
	tween.tween_callback(func() -> void:
		Sfx.play("star", 1.0 + 0.19 * index)
		slot.get_node("Sparks").restart())
	tween.tween_property(star, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Le niveau suivant, si son chapitre est ouvert.
func _next_level(level: LevelData, levels: Array[LevelData]) -> LevelData:
	for other in levels:
		if other.order == level.order + 1 and SaveManager.is_chapter_unlocked(other.chapter, levels):
			return other
	return null


## --- Boutons (reliés dans l'éditeur, onglet Nœud > Signaux) --------------------------

func _on_levels_pressed() -> void:
	Transition.go("res://scenes/level_select.tscn")


func _on_again_pressed() -> void:
	EventBus.run_toggle_requested.emit()


func _on_next_pressed() -> void:
	EventBus.selected_level = _following
	Transition.go("res://scenes/game.tscn")
