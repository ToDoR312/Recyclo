class_name BuildController
extends Node2D
## ============================================================================
## BuildController : tout ce que fait la souris du joueur en phase BUILD.
## ============================================================================
## COMMANDES
##   Clic gauche          poser ; maintenu avec un convoyeur : TRACER une ligne, les
##                        convoyeurs s'orientent tout seuls dans le sens du tracé
##   Clic droit           main pleine : la vider ; main vide : supprimer (maintenu = plusieurs)
##   R                    tourner ce qu'on tient, ou le bâtiment survolé
##   A                    pipette : reprendre le bâtiment survolé
##   Clic sur un trieur   (main vide) choisir son filtre
##   Ctrl+Z / Ctrl+Y      annuler / rétablir
##
## ANNULER : avant chaque action, on garde une copie de toute la construction
## (GridManager.get_player_layout). Annuler = reposer la copie précédente.
## ============================================================================

const MAX_UNDO := 60       ## Nombre maximal d'étapes d'annulation.

@onready var grid: GridManager = get_node("../GridManager")
@onready var fx: Fx = get_node("../Fx")
@onready var camera: CameraController = get_node("../Camera")
@onready var level_manager: LevelManager = get_node("../LevelManager")

var selected: BuildingData = null                 ## Bâtiment tenu (null = main vide).
var direction := Vector2i.RIGHT                   ## Orientation du prochain bâtiment.

var _enabled := true
var _hover := Vector2i.ZERO                       # Case sous la souris.
var _dragging := false                            # Clic gauche maintenu.
var _removing := false                            # Clic droit maintenu.
var _last_cell := Vector2i.ZERO                   # Dernière case du tracé.
var _chain := 0                                   # Longueur du tracé (hauteur du son).
var _last_filter: ItemData = null                 # Filtre donné au prochain trieur...
var _last_filter_right: ItemData = null           # ... et second filtre du prochain trieur double.
var _undo: Array = []
var _redo: Array = []
var _ghost_pos := Vector2.ZERO                    # Position lissée du fantôme.
var _ghost_kick := 0.0                            # Petit rebond du fantôme (rotation, refus).
var _deny := 0.0                                  # Temps restant du clignotement rouge.


func _ready() -> void:
	EventBus.building_selected.connect(_on_building_selected)
	EventBus.phase_changed.connect(_on_phase_changed)
	EventBus.level_loaded.connect(func(level: LevelData) -> void: _last_filter = level.inputs[0].items[0])
	EventBus.undo_requested.connect(undo)
	EventBus.redo_requested.connect(redo)
	EventBus.clear_requested.connect(clear_all)


func _on_building_selected(data: BuildingData) -> void:
	selected = data
	_ghost_kick = 1.0
	_ghost_pos = get_global_mouse_position()


func _on_phase_changed(phase: int) -> void:
	_enabled = phase == EventBus.Phase.BUILD
	_dragging = false
	_removing = false
	if not _enabled and selected != null:
		EventBus.building_selected.emit(null)


## --- Entrées clavier et souris ----------------------------------------------------

# _unhandled_input ne reçoit que ce que l'interface n'a pas consommé : cliquer sur
# un bouton ne pose donc rien dessous.
func _unhandled_input(event: InputEvent) -> void:
	if not _enabled:
		return
	if event is InputEventMouseButton:
		_hover = grid.world_to_grid(get_global_mouse_position())
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_on_left_pressed()
			else:
				_dragging = false
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed and selected != null:
				EventBus.building_selected.emit(null)
				Sfx.play("cancel")
			else:
				_removing = event.pressed
				if _removing:
					_remember()
	elif event.is_action_pressed("undo", true):
		undo()
	elif event.is_action_pressed("redo", true):
		redo()
	elif event.is_action_pressed("rotate_building"):
		_rotate()
	elif event.is_action_pressed("pick_building"):
		_pick()
	elif event.is_action_pressed("cancel") and selected != null:
		EventBus.building_selected.emit(null)
		Sfx.play("cancel")
		get_viewport().set_input_as_handled()      # sinon la pause s'ouvrirait


func _on_left_pressed() -> void:
	if selected == null:
		var building := grid.get_building_at(_hover)
		if building is Sorter:
			EventBus.sorter_clicked.emit(building)
		return
	_dragging = true
	_chain = 0
	_last_cell = _hover
	_remember()
	if _is_belt() and grid.get_building_at(_hover) is Conveyor:
		return            # on part d'un convoyeur existant : il s'orientera au premier pas
	if not _try_place(_hover) and grid.bounds.has_point(_hover):
		_deny = 0.25
		_ghost_kick = 1.0
		Sfx.play("deny")


func _process(delta: float) -> void:
	_hover = grid.world_to_grid(get_global_mouse_position())
	if _enabled:
		# Le bouton a pu être relâché au-dessus de l'interface : on vérifie son état réel.
		_dragging = _dragging and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and selected != null
		_removing = _removing and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		if _dragging and _hover != _last_cell:
			if _is_belt():
				_trace_to(_hover)
			else:
				_try_place(_hover)
				_last_cell = _hover
		elif _removing:
			_try_remove(_hover)
	_deny = maxf(_deny - delta, 0.0)
	_ghost_kick = lerpf(_ghost_kick, 0.0, 1.0 - exp(-12.0 * delta))
	if selected != null:
		_ghost_pos = _ghost_pos.lerp(_ghost_target(), 1.0 - exp(-28.0 * delta))
	queue_redraw()


## --- Actions --------------------------------------------------------------------------

func _is_belt() -> bool:
	return selected != null and selected.id == &"conveyor"


func _try_place(cell: Vector2i) -> bool:
	if not grid.can_place(selected, cell, direction):
		return false
	var building := grid.place(selected, cell, direction)
	if building is Sorter:
		building.filter = _last_filter
	if building is DoubleSorter:
		building.filter_right = _last_filter_right
	_play_place_effects(building)
	return true


# Image, son et secousse d'une pose. Chaque convoyeur d'un même tracé sonne un peu
# plus haut que le précédent.
func _play_place_effects(building: Building) -> void:
	building.play_drop()
	fx.place_dust(building)
	var area := building.data.size.x * building.data.size.y
	if _is_belt():
		Sfx.play("place_belt", minf(0.9 + 0.045 * _chain, 1.9), -4.0)
		_chain += 1
	else:
		Sfx.play("place_big" if area >= 2 else "place", randf_range(0.95, 1.06))
		camera.shake(3.0 + area * 1.6)
	for side in Splitter.DIRECTIONS:       # les voisins 1x1 tressautent
		var other := grid.get_building_at(building.grid_pos + side)
		if other != null and other != building:
			other.play_bump(0.05)


# Tracé : on avance case par case jusqu'à la souris, même si elle a sauté des cases.
func _trace_to(cell: Vector2i) -> void:
	while _last_cell != cell:
		var gap := cell - _last_cell
		var step := Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y))
		var next := _last_cell + step
		# Le convoyeur que l'on quitte se tourne vers la case suivante.
		var previous := grid.get_building_at(_last_cell)
		if previous is Conveyor and not previous.locked:
			grid.redirect(previous, step)
		direction = step
		_last_cell = next
		if grid.get_building_at(next) == null:
			_try_place(next)


func _try_remove(cell: Vector2i) -> void:
	var building := grid.get_building_at(cell)
	if building == null or building.locked:
		return
	fx.remove_puff(building.position)
	Sfx.play("remove", randf_range(0.92, 1.12))
	grid.remove(cell)


func _rotate() -> void:
	_ghost_kick = 1.0
	if selected != null:
		direction = Vector2i(-direction.y, direction.x)
		Sfx.play("rotate", randf_range(0.95, 1.05))
		return
	# Main vide : on tourne le bâtiment survolé, si sa nouvelle empreinte est libre.
	var building := grid.get_building_at(_hover)
	if building == null or building.locked or not building.data.rotatable:
		return
	var old_direction := building.direction
	var origin := building.grid_pos
	var data := building.data
	var options := building.get_options()
	var before := grid.get_player_layout()
	grid.remove(origin, false)
	var new_direction := Vector2i(-old_direction.y, old_direction.x)
	var fits := grid.can_place(data, origin, new_direction)
	var rotated := grid.place(data, origin, new_direction if fits else old_direction)
	rotated.set_options(options)
	rotated.play_bump(0.15)
	if fits:
		_push_undo(before)
	Sfx.play("rotate" if fits else "deny")


func _pick() -> void:
	var building := grid.get_building_at(_hover)
	if building == null or building.locked:
		return
	direction = building.direction
	if building is Sorter:
		_last_filter = building.filter
	if building is DoubleSorter:
		_last_filter_right = building.filter_right
	EventBus.building_selected.emit(building.data)
	Sfx.play("click")


## Le joueur a choisi un filtre dans SorterPopup. `right` : filtre de droite d'un trieur
## double. Un même objet ne peut pas être dans les deux filtres : il change de sortie.
func set_filter(sorter: Sorter, item: ItemData, right := false) -> void:
	_remember()
	if right:
		(sorter as DoubleSorter).filter_right = item
		if sorter.filter == item:
			sorter.filter = null
	else:
		sorter.filter = item
		if sorter is DoubleSorter and sorter.filter_right == item:
			sorter.filter_right = null
	_last_filter = sorter.filter
	if sorter is DoubleSorter:
		_last_filter_right = sorter.filter_right
	sorter.play_bump(0.12)
	level_manager.mark_layout_changed()


## --- Annuler / rétablir -----------------------------------------------------------------

func _remember() -> void:
	_push_undo(grid.get_player_layout())


func _push_undo(layout: Array) -> void:
	_undo.append(layout)
	_redo.clear()
	if _undo.size() > MAX_UNDO:
		_undo.pop_front()


func undo() -> void:
	_swap_layout(_undo, _redo)


func redo() -> void:
	_swap_layout(_redo, _undo)


# Prend la dernière copie de `from`, différente de l'état actuel, et la repose.
func _swap_layout(from: Array, to: Array) -> void:
	if not _enabled:
		return
	var current := grid.get_player_layout()
	while not from.is_empty() and from.back() == current:
		from.pop_back()       # clic sans effet : rien à annuler
	if from.is_empty():
		Sfx.play("deny")
		return
	to.append(current)
	grid.set_player_layout(from.pop_back())
	Sfx.play("undo")


func clear_all() -> void:
	if not _enabled:
		return
	if grid.count_player_cells() == 0:       # rien à effacer
		Sfx.play("deny")
		return
	_remember()
	for building: Building in grid.get_buildings().duplicate():
		if not building.locked:
			fx.remove_puff(building.position)
			grid.remove(building.grid_pos)
	Sfx.play("clear")


## --- Fantôme -------------------------------------------------------------------------------

func _ghost_target() -> Vector2:
	return (Vector2(_hover) + Vector2(selected.oriented_size(direction)) / 2.0) * GridManager.TILE_SIZE


func _draw() -> void:
	if not _enabled:
		return
	var tile := float(GridManager.TILE_SIZE)
	if selected == null:
		var hovered := grid.get_building_at(_hover)
		if hovered != null and not hovered.locked:      # contour du bâtiment survolé
			var size := Vector2(hovered.data.oriented_size(hovered.direction)) * tile
			_draw_frame(Rect2(hovered.position - size / 2.0, size), Color(1, 1, 1, 0.9))
		return
	var valid := grid.can_place(selected, _hover, direction)
	if _is_belt() and grid.get_building_at(_hover) is Conveyor:
		valid = true           # on peut repartir d'un convoyeur existant
	var color := Color("4fb95b") if valid else Color("e2553d")
	var target := _ghost_target()
	var footprint := Vector2(selected.oriented_size(direction)) * tile
	var rect := Rect2(target - footprint / 2.0, footprint)
	draw_rect(rect, Color(color, 0.28))
	_draw_frame(rect, color)

	# Le bâtiment lui-même, qui suit la souris avec un léger retard et rebondit.
	var tint := Color(1, 1, 1, 0.75) if valid else Color(1, 0.45, 0.4, 0.7)
	var shake := Vector2(sin(_deny * 60.0) * 14.0 * _deny * 4.0, 0)
	draw_set_transform(_ghost_pos + shake, 0.0, Vector2.ONE * (1.0 + 0.12 * _ghost_kick))
	if _is_belt():
		var turn := Conveyor.get_turn_side(grid, _hover, direction) if valid else Vector2i.ZERO
		Conveyor.draw_belt(self, selected, Vector2.ZERO, direction, turn, tint)
	else:
		if selected.connectors != null:
			draw_texture_rect(selected.connectors, Rect2((Conveyor.ART_CENTER - Conveyor.ART_SIZE / 2.0) * tile, Conveyor.ART_SIZE * tile), false, tint)
		selected.draw_sheet(self, Vector2.ZERO, direction, tint)
		Machine.draw_ports(self, selected, Vector2.ZERO, direction)
		if selected.id == &"sorter" and _last_filter != null:
			DrawUtils.draw_item(self, Vector2(0, -tile * 0.155), _last_filter, tile * 0.42, tint)
	draw_set_transform(Vector2.ZERO)


# Cadre à quatre coins, plus léger qu'un rectangle complet.
func _draw_frame(rect: Rect2, color: Color) -> void:
	var length := 26.0
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var p := rect.position + rect.size * corner
		var inward := Vector2.ONE - corner * 2.0
		draw_line(p - Vector2(inward.x * 3.5, 0), p + Vector2(inward.x * length, 0), color, 7.0)
		draw_line(p - Vector2(0, inward.y * 3.5), p + Vector2(0, inward.y * length), color, 7.0)
