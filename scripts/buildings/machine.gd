class_name Machine
extends Building
## ============================================================================
## Machine : machine GÉNÉRIQUE qui exécute la recette de sa fiche (data.recipe).
## ============================================================================
## Toutes les machines du jeu utilisent cette classe. Une nouvelle machine = une
## nouvelle fiche dans data/buildings/, sans nouveau code.
##
## CYCLE
##   1. les ingrédients arrivent dans _input_stock ;
##   2. s'ils sont tous là et que la sortie a de la place, un cycle démarre ;
##   3. _progress monte jusqu'à recipe.craft_time ;
##   4. les produits vont dans _output_stock puis sont poussés dehors.
##
## DEUX TYPES D'ENTRÉES / SORTIES
##   - SANS ports (machines 1x1) : entrée par l'arrière et les côtés, sortie devant.
##   - AVEC ports : chaque port n'accepte ou n'émet qu'un objet précis. Une pastille
##     avec l'image de l'objet est dessinée sur chaque port.
## ============================================================================

const OUTPUT_CAPACITY := 5     ## Produits en attente au maximum, par type.
const INPUT_CYCLES := 2        ## Ingrédients stockés au maximum, en nombre de cycles.
const ANIM_TIME := 0.8         ## Durée d'une boucle d'animation (secondes).

var _input_stock: Dictionary[ItemData, int] = {}
var _output_stock: Dictionary[ItemData, int] = {}
var _crafting := false
var _progress := 0.0
var _anim := 0.0               # Position dans la boucle d'animation (0 à 1).


func reset_state() -> void:
	_input_stock.clear()
	_output_stock.clear()
	_crafting = false
	_progress = 0.0
	queue_redraw()


func can_accept(item: ItemData, from_pos: Vector2i) -> bool:
	var index := data.recipe.input_items.find(item)
	if index == -1 or not _is_entry(item, from_pos):
		return false
	return _input_stock.get(item, 0) < data.recipe.input_counts[index] * INPUT_CYCLES


# L'objet arrive-t-il par une entrée autorisée ?
func _is_entry(item: ItemData, from_pos: Vector2i) -> bool:
	if data.input_ports.is_empty():
		return from_pos != grid_pos + direction
	for port in data.input_ports:
		if port.item == item and get_port_cell(port) + get_port_side(port) == from_pos:
			return true
	return false


func accept(item: ItemData, _from_pos: Vector2i) -> void:
	_input_stock[item] = _input_stock.get(item, 0) + 1


func tick(delta: float) -> void:
	if not _crafting and _can_start():
		for i in data.recipe.input_items.size():
			_input_stock[data.recipe.input_items[i]] -= data.recipe.input_counts[i]
		_crafting = true
		_progress = 0.0
	if _crafting:
		grid.touch()
		_progress += delta * data.speed
		_anim = fmod(_anim + delta / ANIM_TIME, 1.0)
		queue_redraw()
		if _progress >= data.recipe.craft_time:
			_finish_cycle()
	_push_outputs()


func _can_start() -> bool:
	var recipe := data.recipe
	for i in recipe.input_items.size():
		if _input_stock.get(recipe.input_items[i], 0) < recipe.input_counts[i]:
			return false
	for item in recipe.output_items:
		if _output_stock.get(item, 0) >= OUTPUT_CAPACITY:
			return false
	return true


func _finish_cycle() -> void:
	_crafting = false
	for i in data.recipe.output_items.size():
		var item := data.recipe.output_items[i]
		_output_stock[item] = _output_stock.get(item, 0) + data.recipe.output_counts[i]
	play_bump(0.05)
	grid.machine_finished.emit(self)     # Fx : bouffée de vapeur et son


# Pousse au plus un produit par sortie et par pas.
func _push_outputs() -> void:
	if data.output_ports.is_empty():
		_push_one(data.recipe.output_items[0], grid_pos, grid_pos + direction)
		return
	for port in data.output_ports:
		var cell := get_port_cell(port)
		_push_one(port.item, cell, cell + get_port_side(port))


func _push_one(item: ItemData, from: Vector2i, to: Vector2i) -> void:
	if _output_stock.get(item, 0) > 0 and push_item(item, from, to):
		_output_stock[item] -= 1


func _draw() -> void:
	data.draw_sheet(self, Vector2.ZERO, direction, int(_anim * data.frames) % data.frames)
	draw_ports(self, data, Vector2.ZERO, direction)
	if _crafting:      # petite barre d'avancement au pied de la machine
		var tile := float(GridManager.TILE_SIZE)
		var half := Vector2(data.oriented_size(direction)) * tile / 2.0
		var width := minf(half.x * 1.2, tile * 1.2)
		var bar := Rect2(-width / 2.0, half.y - tile * 0.13, width, tile * 0.08)
		draw_rect(bar.grow(3.0), Color(0.07, 0.1, 0.14, 0.85))
		bar.size.x *= clampf(_progress / data.recipe.craft_time, 0.0, 1.0)
		draw_rect(bar, Color("ffd34e"))


## Pastilles des ports (statique : aussi utilisée par le fantôme de pose).
static func draw_ports(canvas: CanvasItem, p_data: BuildingData, center: Vector2, dir: Vector2i, alpha := 1.0) -> void:
	var tile := float(GridManager.TILE_SIZE)
	var top_left := center - Vector2(p_data.oriented_size(dir)) * tile / 2.0
	for is_input in [true, false]:
		for port: PortData in (p_data.input_ports if is_input else p_data.output_ports):
			var cell := top_left + (Vector2(p_data.oriented_cell(port.cell, dir)) + Vector2(0.5, 0.5)) * tile
			var pos := cell + Vector2(p_data.oriented_side(port.side, dir)) * tile * 0.3 + Vector2(0, -tile * 0.1)
			DrawUtils.draw_badge(canvas, pos, port.item, tile * 0.17, Color("f5a623") if is_input else Color("4fb95b"), alpha)
