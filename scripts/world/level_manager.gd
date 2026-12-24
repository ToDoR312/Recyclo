class_name LevelManager
extends Node
## ============================================================================
## LevelManager : charge un niveau, gère ses phases et déclare la réussite.
## ============================================================================
## DÉROULEMENT
##   BUILD  --(Lancer)-->  RUN  --(sorties toutes remplies)-->  COMPLETE
##   Depuis RUN ou COMPLETE, le bouton ramène à BUILD : la construction est
##   conservée, les objets et compteurs sont remis à zéro.
##
## LIENS
##   - EventBus.selected_level : niveau choisi dans le menu.
##   - GridManager : pose les entrées/sorties, lance et arrête la simulation.
##   - SaveManager : construction, étoiles.
## ============================================================================

const INPUT_DATA: BuildingData = preload("res://data/level_input.tres")
const OUTPUT_DATA: BuildingData = preload("res://data/level_output.tres")
const STALL_DELAY := 2.0      ## Secondes simulées sans mouvement avant de prévenir.

@onready var grid: GridManager = get_node("../GridManager")
@onready var decor: WorldDecor = get_node("../WorldDecor")
@onready var fx: Fx = get_node("../Fx")
@onready var camera: CameraController = get_node("../Camera")

var level: LevelData
var phase: int = EventBus.Phase.BUILD
var outputs: Array[LevelOutput] = []

var _layout_changed := false     # Construction à enregistrer.
var _stall_reported := false     # Blocage déjà signalé pendant cet essai.


func _ready() -> void:
	EventBus.run_toggle_requested.connect(toggle_run)
	EventBus.building_placed.connect(_on_layout_changed)
	EventBus.building_removed.connect(_on_layout_changed)
	# On attend que toute la scène (interface comprise) soit prête.
	_load_level.call_deferred()


func _load_level() -> void:
	level = EventBus.selected_level
	if level == null:       # scène de jeu lancée seule depuis l'éditeur
		level = DataLoader.load_levels()[0]
	for data in level.available_buildings:
		data.request_anim()
	grid.setup_level(level)
	grid.speed = SaveManager.get_setting("speed")
	decor.build(level)

	for terminal in level.inputs:
		var input := grid.place(INPUT_DATA, terminal.cell, terminal.direction, true) as LevelInput
		input.locked = true
		input.configure(terminal)
	for terminal in level.outputs:
		var output := grid.place(OUTPUT_DATA, terminal.cell, terminal.direction, true) as LevelOutput
		output.locked = true
		output.index = outputs.size()
		output.configure(terminal)
		output.progress_changed.connect(_on_output_changed)
		outputs.append(output)

	grid.set_player_layout(SaveManager.get_layout(level))
	_layout_changed = false
	# Apparition en cascade, de gauche à droite.
	for building in grid.get_buildings():
		building.play_drop(0.25 + building.position.x * 0.0004)
	camera.fit(level.grid_size)
	EventBus.level_loaded.emit(level)
	EventBus.cells_used_changed.emit(grid.count_player_cells())
	_set_phase(EventBus.Phase.BUILD)


# En quittant le niveau : on libère les planches d'animation.
func _exit_tree() -> void:
	if level != null:
		for data in level.available_buildings:
			data.release_anim()


func toggle_run() -> void:
	grid.reset_simulation()
	_stall_reported = false
	if phase == EventBus.Phase.BUILD:
		_set_phase(EventBus.Phase.RUN)
		Sfx.play("run")
	else:
		_set_phase(EventBus.Phase.BUILD)
		Sfx.play("stop")


func _set_phase(new_phase: int) -> void:
	phase = new_phase
	grid.running = phase == EventBus.Phase.RUN
	EventBus.phase_changed.emit(phase)


# Livraison (ou remise à zéro) : effets, puis test de victoire.
func _on_output_changed(output: LevelOutput) -> void:
	EventBus.delivery_changed.emit(output)
	if phase != EventBus.Phase.RUN or output.delivered == 0:
		return
	fx.delivery(output.position, output.is_complete())
	# La note monte avec la progression de la sortie.
	Sfx.play("deliver", 0.85 + 0.65 * output.delivered / output.required, -3.0)
	if output.is_complete():
		Sfx.play("output_full")
	if outputs.all(func(o: LevelOutput) -> bool: return o.is_complete()):
		_complete()


func _complete() -> void:
	_set_phase(EventBus.Phase.COMPLETE)
	var cells := grid.count_player_cells()
	var stars := level.stars_for(cells)
	SaveManager.record_result(level, stars, cells)
	camera.shake(10.0)
	EventBus.level_completed.emit(stars, cells)


func _on_layout_changed(_building: Building) -> void:
	_layout_changed = true


## À appeler quand un réglage change sans pose ni retrait (filtre d'un trieur).
func mark_layout_changed() -> void:
	_layout_changed = true


func _process(_delta: float) -> void:
	# Au plus une écriture par image, même quand on trace une longue ligne.
	if _layout_changed and level != null:
		_layout_changed = false
		SaveManager.save_layout(level, grid.get_player_layout())
		EventBus.cells_used_changed.emit(grid.count_player_cells())
	if phase == EventBus.Phase.RUN and not _stall_reported and grid.idle_time > STALL_DELAY:
		_stall_reported = true
		EventBus.simulation_stalled.emit()
