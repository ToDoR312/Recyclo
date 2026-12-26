class_name GridManager
extends Node2D
## ============================================================================
## GridManager : la grille de jeu et le « chef d'orchestre » de la simulation.
## ============================================================================
## RÔLES
##   1. Savoir quel bâtiment occupe quelle case (_cells).
##   2. Poser, retirer et tourner des bâtiments.
##   3. Faire avancer tous les bâtiments (step), dans leur ordre de pose. Ils n'ont
##      pas leur propre horloge : le résultat est identique à chaque essai et à
##      toutes les vitesses.
##   4. Mesurer le temps écoulé sans mouvement (idle_time) pour détecter un blocage.
##
## COORDONNÉES : une CASE est un Vector2i ; le MONDE est en pixels (TILE_SIZE par case).
## ============================================================================

## Un cycle de fabrication vient de se terminer (Machine -> Fx).
@warning_ignore("unused_signal")     # émis par Machine
signal machine_finished(machine: Machine)

const TILE_SIZE := 128
const LAYER_ITEMS := 20      ## Couche d'affichage des objets : tapis en dessous, machines au-dessus.

var bounds := Rect2i()                          ## Zone constructible, en cases.
var running := false                            ## Vrai pendant la phase RUN.
var speed := 1                                  ## Pas de simulation par image physique (1, 2, 4 ou 8).
var belt_phase := 0.0                           ## Temps simulé, lu par l'animation des tapis.
var idle_time := 0.0                            ## Secondes simulées sans aucun mouvement.

var _cells: Dictionary[Vector2i, Building] = {} # Un bâtiment 2x2 y figure 4 fois.
var _buildings: Array[Building] = []            # Ordre de pose = ordre de simulation.
var _obstacles: Dictionary[Vector2i, bool] = {}


func _physics_process(delta: float) -> void:
	# Accélérer = répéter le même pas, jamais l'allonger. `running` est revérifié
	# à chaque pas : le niveau peut être réussi au milieu de la boucle.
	for i in speed:
		if running:
			step(delta)


## Un pas de simulation.
func step(delta: float) -> void:
	idle_time += delta
	belt_phase += delta
	for building in _buildings:
		building.tick(delta)


## Appelée dès que quelque chose bouge ou travaille.
func touch() -> void:
	idle_time = 0.0


func setup_level(level: LevelData) -> void:
	bounds = Rect2i(Vector2i.ZERO, level.grid_size)
	for cell in level.obstacles:
		_obstacles[cell] = true


## Retour à l'état de départ : la construction reste, les objets disparaissent.
func reset_simulation() -> void:
	idle_time = 0.0
	for building in _buildings:
		building.reset_state()


## Position monde du centre d'une case.
static func cell_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE


func world_to_grid(pos: Vector2) -> Vector2i:
	return Vector2i((pos / TILE_SIZE).floor())


func get_building_at(cell: Vector2i) -> Building:
	return _cells.get(cell)


## Tous les bâtiments (lecture seule).
func get_buildings() -> Array[Building]:
	return _buildings


## L'empreinte est-elle libre ? `ignore_bounds` : pour les entrées/sorties du niveau.
func can_place(data: BuildingData, cell: Vector2i, direction: Vector2i, ignore_bounds := false) -> bool:
	for c in data.footprint(cell, direction):
		if not ignore_bounds and not bounds.has_point(c):
			return false
		if _cells.has(c) or _obstacles.has(c):
			return false
	return true


## Pose un bâtiment. Renvoie null si la place est prise.
func place(data: BuildingData, cell: Vector2i, direction: Vector2i, ignore_bounds := false) -> Building:
	if not can_place(data, cell, direction, ignore_bounds):
		return null
	var building := data.scene.instantiate() as Building
	building.setup(data, cell, direction, self)
	_buildings.append(building)
	for c in building.get_cells():
		_cells[c] = building
	add_child(building)
	_notify_around(building)
	EventBus.building_placed.emit(building)
	return building


# Prévient les bâtiments qui touchent `building` : un convoyeur peut devenir un virage.
func _notify_around(building: Building) -> void:
	var cells := building.get_cells()
	for cell in cells:
		for side in Splitter.DIRECTIONS:
			var other := get_building_at(cell + side)
			if other != null and other != building:
				other.neighbour_changed()


## Retire le bâtiment de la case. `animate` = false : disparition immédiate.
func remove(cell: Vector2i, animate := true) -> void:
	var building := get_building_at(cell)
	if building == null:
		return
	for c in building.get_cells():
		_cells.erase(c)
	_buildings.erase(building)
	if animate:
		building.play_remove()
	else:
		building.queue_free()
	_notify_around(building)
	EventBus.building_removed.emit(building)


## Change l'orientation d'un convoyeur sans le reconstruire (tracé à la souris).
func redirect(building: Building, direction: Vector2i) -> void:
	if building.direction == direction:
		return
	building.direction = direction
	building.neighbour_changed()
	_notify_around(building)
	EventBus.building_placed.emit(building)     # les voisins revoient leur forme


## Nombre de cases occupées par le joueur : c'est ce qui donne les étoiles.
func count_player_cells() -> int:
	var count := 0
	for building in _buildings:
		if not building.locked:
			count += building.data.size.x * building.data.size.y
	return count


## La construction du joueur sous forme enregistrable (sauvegarde, annuler).
func get_player_layout() -> Array:
	var layout: Array = []
	for building in _buildings:
		if building.locked:
			continue
		var entry := {
			"building": building.data.resource_path,
			"cell": building.grid_pos,
			"direction": building.direction,
		}
		entry.merge(building.get_options())       # filtres des trieurs
		layout.append(entry)
	return layout


## Remplace toute la construction du joueur par `layout`.
func set_player_layout(layout: Array) -> void:
	for building: Building in _buildings.duplicate():
		if not building.locked:
			remove(building.grid_pos, false)
	for entry: Dictionary in layout:
		if not ResourceLoader.exists(entry.building):
			continue
		var building := place(load(entry.building), entry.cell, entry.direction)
		if building != null:
			building.set_options(entry)
