class_name WorldDecor
extends Node2D
## ============================================================================
## WorldDecor : sol, mur d'enceinte, obstacles et décor autour de l'atelier.
## ============================================================================
## NŒUDS (dans game.tscn) : Ground (sol extérieur répété), Wall (mur, étiré à la taille
## de la grille) et Props (rempli de Prop, scenes/world/prop.tscn). Les dalles sont
## dessinées par ce script, car leur nombre dépend du niveau.
## Uniquement visuel. Construit une fois par niveau (build). Le décor extérieur
## est tiré au hasard avec le numéro du niveau comme graine : il est donc toujours
## le même pour un niveau donné.
## ============================================================================

const PROP: PackedScene = preload("res://scenes/world/prop.tscn")
const DIR := "res://assets/sprites/world/"
const OBSTACLES: Array[String] = ["crate", "barrels", "bale", "pallet"]
const PROPS: Array[String] = ["plant", "bin_blue", "bin_yellow", "bin_green", "cone", "pallet", "bale", "barrels", "plant"]
const SPRITE_CELLS := 1.8      ## Taille d'une image de décor, en cases.

var _level: LevelData
var _floors: Array[Texture2D] = []


func build(level: LevelData) -> void:
	_level = level
	for i in 3:
		_floors.append(load(DIR + "floor_%d.png" % i))
	# Le mur entoure la grille, avec une case de plus de chaque côté.
	$Wall.size = (Vector2(level.grid_size) + Vector2(2, 2)) * BuildingData.ART_PPC
	for cell in level.obstacles:
		var kind := OBSTACLES[absi(cell.x * 7 + cell.y * 3 + level.order) % OBSTACLES.size()]
		_add_sprite(kind, GridManager.cell_center(cell), GridManager.LAYER_ITEMS + 2 + cell.y)
	_add_props()
	queue_redraw()


func _add_sprite(sprite_name: String, pos: Vector2, layer: int) -> void:
	var sprite: Sprite2D = PROP.instantiate()
	sprite.texture = load(DIR + sprite_name + ".png")
	sprite.scale = Vector2.ONE * SPRITE_CELLS * GridManager.TILE_SIZE / sprite.texture.get_width()
	sprite.position = pos
	sprite.z_index = layer             # couche absolue (Z as Relative décoché dans la scène)
	$Props.add_child(sprite)


# Quelques objets de décor, loin des entrées et des sorties.
func _add_props() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _level.order * 977
	var used: Array[Vector2] = []
	for terminal in _level.inputs + _level.outputs:
		used.append(GridManager.cell_center(terminal.cell))
	var inner := Rect2(Vector2.ZERO, Vector2(_level.grid_size)).grow(1.0)
	var outer := inner.grow_individual(5.0, 2.0, 5.0, 2.0)
	for attempt in 300:
		var cell := Vector2(rng.randf_range(outer.position.x, outer.end.x), rng.randf_range(outer.position.y, outer.end.y))
		var pos := cell * GridManager.TILE_SIZE
		if inner.grow(0.6).has_point(cell) or used.any(func(p: Vector2) -> bool: return p.distance_to(pos) < 230.0):
			continue
		used.append(pos)
		_add_sprite(PROPS[rng.randi() % PROPS.size()], pos, -4)
		if used.size() > 14 + _level.grid_size.x / 2.0:
			return


# Dalles du sol, avec trois variantes.
func _draw() -> void:
	if _level == null:
		return
	var tile := Vector2.ONE * GridManager.TILE_SIZE
	for x in _level.grid_size.x:
		for y in _level.grid_size.y:
			var variant := 0
			var h := absi((x * 73856093) ^ (y * 19349663) ^ (_level.order * 83492791)) % 9
			if h < 3:
				variant = 1
			elif h == 3:
				variant = 2
			draw_texture_rect(_floors[variant], Rect2(Vector2(x, y) * tile, tile), false)
