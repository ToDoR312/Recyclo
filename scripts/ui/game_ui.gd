class_name GameUI
extends CanvasLayer
## ============================================================================
## GameUI : l'interface pendant un niveau (scenes/ui/game_ui.tscn).
## ============================================================================
##   Haut gauche : nom du niveau, objectifs (une ligne par sortie)
##   Haut droite : cases occupées, seuils d'étoiles, pause
##   Bas gauche  : annuler, rétablir, tout effacer      Bas centre : BuildBar
##   Bas droite  : vitesse, bouton Lancer / Arrêter     Gauche : robot conseiller
##
## Tout est dans la scène, sauf les lignes d'objectif (GoalRow), une par sortie du niveau.
## Les nœuds écrits %Nom sont trouvés par leur nom unique, où qu'ils soient dans la scène.
##
## Elle ne connaît ni la grille ni la simulation : tout passe par EventBus.
## ============================================================================

const SPEEDS: Array[int] = [1, 2, 4, 8]    ## Dans l'ordre des boutons de %Speeds.
const GOAL_ROW: PackedScene = preload("res://scenes/ui/components/goal_row.tscn")

@onready var grid: GridManager = get_node("../World/GridManager")
@onready var pause_menu: PauseMenu = get_node("../PauseMenu")

@onready var _title: Label = %Title
@onready var _goals: VBoxContainer = %Goals
@onready var _cells: Label = %CellCount
@onready var _star_rows: Array[HBoxContainer] = [%ThreeStars, %TwoStars]
@onready var _tools: HBoxContainer = %Tools
@onready var _speeds: HBoxContainer = %Speeds
@onready var _run: JuicyButton = %Run
@onready var _help: Label = %Help
@onready var _robot: RobotBubble = %RobotBubble

var _level: LevelData


func _ready() -> void:
	_paint_speeds()
	EventBus.level_loaded.connect(_on_level_loaded)
	EventBus.phase_changed.connect(_on_phase_changed)
	EventBus.delivery_changed.connect(_on_delivery_changed)
	EventBus.cells_used_changed.connect(_on_cells_changed)
	EventBus.simulation_stalled.connect(func() -> void:
		_robot.say("Plus rien ne bouge. Arrête la chaîne et cherche où les objets s'accumulent."))
	SaveManager.bindings_changed.connect(_refresh_help)


## --- Boutons (reliés dans l'éditeur, onglet Nœud > Signaux) --------------------------

func _on_pause_pressed() -> void:
	pause_menu.open()


func _on_undo_pressed() -> void:
	EventBus.undo_requested.emit()


func _on_redo_pressed() -> void:
	EventBus.redo_requested.emit()


func _on_clear_pressed() -> void:
	EventBus.clear_requested.emit()


# LevelManager joue le son « run » ou « stop » : le bouton lui-même est muet.
func _on_run_pressed() -> void:
	EventBus.run_toggle_requested.emit()


# `speed` : valeur donnée dans l'éditeur, à la connexion du signal (Extra Call Arguments).
func _on_speed_pressed(speed: int) -> void:
	grid.speed = speed
	SaveManager.set_setting("speed", speed)
	_paint_speeds()


func _paint_speeds() -> void:
	for i in SPEEDS.size():
		_speeds.get_child(i).set_color(UiKit.AMBER if SPEEDS[i] == SaveManager.get_setting("speed") else UiKit.INK)


## --- Réactions -----------------------------------------------------------------------------

func _on_level_loaded(level: LevelData) -> void:
	_level = level
	_refresh_title()
	for terminal in level.outputs:
		var row: GoalRow = GOAL_ROW.instantiate()
		_goals.add_child(row)
		row.setup(terminal, level.outputs.size() > 5)
	_star_rows[0].get_node("Limit").text = "max %d" % level.three_star_cells
	_star_rows[1].get_node("Limit").text = "max %d" % level.two_star_cells
	_refresh_help()
	if SaveManager.get_stars(level) == 0:
		_robot.say(level.tip)


func _on_phase_changed(phase: int) -> void:
	var building := phase == EventBus.Phase.BUILD
	_run.text = "Lancer" if building else "Arrêter"
	_run.icon = UiKit.icon("play" if building else "stop")
	_run.set_color(UiKit.GREEN if building else UiKit.RED)
	_run.kick(2.5)
	_tools.modulate.a = 1.0 if building else 0.35
	for button: JuicyButton in _tools.get_children():
		button.disabled = not building
	_help.visible = building
	if phase != EventBus.Phase.BUILD:
		_robot.hide_bubble()


func _on_delivery_changed(output: LevelOutput) -> void:
	_goals.get_child(output.index).set_progress(output)


func _on_cells_changed(count: int) -> void:
	_cells.text = str(count)
	_cells.pivot_offset = _cells.size / 2.0
	_cells.scale = Vector2(1.18, 1.18)
	_cells.create_tween().tween_property(_cells, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _level != null:       # les rangées d'étoiles hors d'atteinte s'estompent
		_star_rows[0].modulate.a = 1.0 if count <= _level.three_star_cells else 0.35
		_star_rows[1].modulate.a = 1.0 if count <= _level.two_star_cells else 0.35


# Les textes fixes se traduisent tout seuls ; ceux qui sont composés ici sont à refaire.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _level != null:
		_refresh_title()
		_refresh_help()


func _refresh_title() -> void:
	_title.text = "%d. %s" % [_level.order, tr(_level.display_name)]


func _refresh_help() -> void:
	_help.text = tr("Clic gauche : poser / tracer     Clic droit : supprimer     %s : tourner     %s : pipette     %s : lancer") % [
		SaveManager.get_key_name("rotate_building"), SaveManager.get_key_name("pick_building"), SaveManager.get_key_name("toggle_run")]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_run"):
		_run.kick(-3.0)
		EventBus.run_toggle_requested.emit()
