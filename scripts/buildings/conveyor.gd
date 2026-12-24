class_name Conveyor
extends Building
## ============================================================================
## Conveyor : convoyeur. Les objets sont des DONNÉES (Slot), pas des nœuds.
## ============================================================================
## PRINCIPE
##   Chaque objet a une position `progress` sur la case : 0 = bord d'entrée,
##   1 = bord de sortie. _slots[0] est l'objet de tête, _slots[-1] le dernier.
##   - la tête s'arrête à 1.0 si le bâtiment suivant refuse ;
##   - les autres s'arrêtent à MIN_SPACING derrière le précédent ;
##   - un convoyeur plein refuse les nouveaux objets : le bouchon remonte.
##
## ENTRÉES : l'arrière et les deux côtés. SORTIE : l'avant.
##
## VIRAGE
##   Si rien n'arrive par l'arrière et qu'un seul côté l'alimente, le convoyeur
##   prend la forme d'un virage (get_turn_side). C'est purement visuel.
##
## LIENS
##   - Les objets sont dessinés par ItemLayer, au-dessus de tous les tapis.
##   - BuildController utilise get_turn_side / draw_belt pour le fantôme.
## ============================================================================

const MAX_ITEMS := 2          ## Objets au maximum sur une case.
const MIN_SPACING := 0.5      ## Écart minimal entre deux objets (fraction de case).
const ART_SIZE := Vector2(1.1, 1.3)   ## Taille d'une image, en cases : elle déborde de la case.
const ART_CENTER := Vector2(0, -0.1)  ## Son centre : les rails, surélevés, dépassent vers le haut.
const ARC := PI / 4.0         ## Longueur d'un virage, en cases (une ligne droite fait 1).
const CHEVRON_PERIOD := 0.25  ## Écart entre deux chevrons du tapis (défini dans Blender).
const BELT_LIFT := 0.065      ## Décalage vers le haut (en cases) : le tapis est surélevé et vu de biais.
const FRAMES := 16            ## Images par période de chevron.


## Un objet posé sur le tapis.
class Slot:
	var item: ItemData
	var progress := 0.0
	var side: Vector2i        # Côté d'arrivée : sert à dessiner la bonne trajectoire.


var _slots: Array[Slot] = []
var _turn := Vector2i.ZERO    # Côté d'entrée du virage, ZERO = droit.
var _frame := 0               # Image du tapis affichée.


func _ready() -> void:
	super()
	# Un voisin posé ou retiré peut me transformer en virage.
	EventBus.building_placed.connect(func(_b: Building) -> void: refresh_shape())
	EventBus.building_removed.connect(func(_b: Building) -> void: refresh_shape())
	refresh_shape()


# Les tapis sont sous les objets (9) et les machines (10 et plus). Entre eux, ceux
# des lignes du bas passent devant : leurs rails recouvrent la coupe du tapis d'au-dessus.
func _get_layer() -> int:
	return clampi(grid_pos.y, 0, 8)


func refresh_shape() -> void:
	_turn = get_turn_side(grid, grid_pos, direction)
	_show_body()


func reset_state() -> void:
	_slots.clear()


func can_accept(_item: ItemData, from_pos: Vector2i) -> bool:
	if from_pos == grid_pos + direction:      # jamais par l'avant
		return false
	if _slots.size() >= MAX_ITEMS:
		return false
	return _slots.is_empty() or _slots.back().progress >= MIN_SPACING


func accept(item: ItemData, from_pos: Vector2i) -> void:
	var slot := Slot.new()
	slot.item = item
	slot.side = from_pos - grid_pos
	_slots.append(slot)


func tick(delta: float) -> void:
	var step := data.speed * delta
	for i in _slots.size():
		var limit := 1.0 if i == 0 else _slots[i - 1].progress - MIN_SPACING
		var next := maxf(_slots[i].progress, minf(_slots[i].progress + step, limit))
		if next > _slots[i].progress:
			grid.touch()
		_slots[i].progress = next
	if not _slots.is_empty() and _slots[0].progress >= 1.0:
		if push_item(_slots[0].item, grid_pos, grid_pos + direction):
			_slots.pop_front()


## Le tapis défile pendant la simulation. Tous les tapis lisent la même phase
## (GridManager.belt_phase), ils restent donc parfaitement synchronisés.
func _process(_delta: float) -> void:
	var frame := int(fposmod(grid.belt_phase * data.speed / CHEVRON_PERIOD, 1.0) * FRAMES) % FRAMES
	if frame != _frame:
		_frame = frame
		_show_body()


# Le nœud Body montre une image de la planche : une ligne par forme, une colonne par
# étape du défilement.
func _show_body() -> void:
	_body.texture = data.sheet
	_body.region_rect = belt_region(data, direction, _turn, _frame)


## Dessine mes objets sur `canvas` (appelée par ItemLayer).
func draw_items(canvas: CanvasItem) -> void:
	var tile := float(GridManager.TILE_SIZE)
	for slot in _slots:
		var pos := position + (item_offset(slot.progress, slot.side) - Vector2(0, BELT_LIFT)) * tile
		DrawUtils.draw_item(canvas, pos, slot.item, tile * 0.52)


## Position d'un objet, en fraction de case par rapport au centre.
func item_offset(t: float, side: Vector2i) -> Vector2:
	if _turn != Vector2i.ZERO and side == _turn:
		return arc_point(t, side, direction)
	# Trajet en deux segments : bord d'arrivée -> centre -> bord de sortie.
	if t < 0.5:
		return Vector2(side) * (0.5 - t)
	return Vector2(direction) * (t - 0.5)


## --- Fonctions statiques (aussi utilisées par le fantôme) -----------------------

## Côté d'où arrive le virage, ou ZERO si le convoyeur en `cell` est droit.
static func get_turn_side(p_grid: GridManager, cell: Vector2i, dir: Vector2i) -> Vector2i:
	if _is_fed_from(p_grid, cell, -dir):
		return Vector2i.ZERO
	var left := Vector2i(dir.y, -dir.x)
	var fed_left := _is_fed_from(p_grid, cell, left)
	if fed_left == _is_fed_from(p_grid, cell, -left):   # aucun côté, ou les deux
		return Vector2i.ZERO
	return left if fed_left else -left


# Le voisin du côté `side` envoie-t-il ses objets vers `cell` ?
static func _is_fed_from(p_grid: GridManager, cell: Vector2i, side: Vector2i) -> bool:
	var other := p_grid.get_building_at(cell + side)
	if other == null or other is LevelOutput:
		return false
	if other is Splitter or other is Junction:
		return true
	if other is Sorter:                       # avant et côtés, pas l'arrière
		return cell != other.grid_pos - other.direction
	if not other.data.output_ports.is_empty():
		for port in other.data.output_ports:
			if other.get_port_cell(port) + other.get_port_side(port) == cell:
				return true
		return false
	return other.grid_pos + other.direction == cell


## Point du quart de cercle reliant le côté `side` à la sortie `dir`.
## Un virage est plus court qu'une ligne droite : `t` est converti pour que l'objet
## garde sa vitesse au raccord et ralentisse au milieu, exactement comme les chevrons
## (même formule que `warp` dans tools/blender/machines.py).
static func arc_point(t: float, side: Vector2i, dir: Vector2i) -> Vector2:
	var from := Vector2(side)
	var to := Vector2(dir)
	var length := t - (1.0 - ARC) * (3.0 * t * t - 2.0 * t * t * t)
	var angle := length / ARC * PI / 2.0
	return (from + to) * 0.5 + (-to * cos(angle) - from * sin(angle)) * 0.5


## Zone de la planche à afficher, en pixels. Lignes de la planche : 0-3 droites, 4-7 virages venant de
## la gauche du sens de marche, 8-11 virages venant de la droite.
static func belt_region(p_data: BuildingData, dir: Vector2i, turn: Vector2i, frame: int) -> Rect2:
	var row := p_data.rotation_steps(dir)
	if turn == Vector2i(dir.y, -dir.x):
		row = 4 + [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT].find(dir)
	elif turn != Vector2i.ZERO:
		row = 8 + [Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT].find(dir)
	var source := ART_SIZE * BuildingData.ART_PPC
	return Rect2(Vector2(frame, row) * source, source)


## Dessine un tapis immobile : utilisée par le fantôme de pose.
static func draw_belt(canvas: CanvasItem, p_data: BuildingData, center: Vector2, dir: Vector2i, turn: Vector2i, tint := Color.WHITE) -> void:
	var world := ART_SIZE * GridManager.TILE_SIZE
	var middle := center + ART_CENTER * GridManager.TILE_SIZE
	canvas.draw_texture_rect_region(p_data.sheet, Rect2(middle - world / 2.0, world), belt_region(p_data, dir, turn, 0), tint)
