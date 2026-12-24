class_name Sorter
extends Building
## ============================================================================
## Sorter : trieur. Laisse passer UN type d'objet tout droit, dévie les autres.
## ============================================================================
##   - Entrée : par l'arrière uniquement.
##   - `filter` : l'objet choisi continue TOUT DROIT.
##   - Les autres sortent par les CÔTÉS (droite du sens de marche d'abord, puis gauche).
## Le filtre se choisit en cliquant sur le trieur (voir SorterPopup) ; il est
## enregistré avec la construction.
## ============================================================================

const TRANSIT := 0.2

var filter: ItemData = null:
	set(value):
		filter = value
		queue_redraw()

var _item: ItemData = null
var _timer := 0.0
var _anim := 0.0


func reset_state() -> void:
	_item = null
	_timer = 0.0
	queue_redraw()


func can_accept(_new_item: ItemData, from_pos: Vector2i) -> bool:
	return _item == null and from_pos == grid_pos - direction


func accept(item: ItemData, _from_pos: Vector2i) -> void:
	_item = item
	_timer = TRANSIT


func tick(delta: float) -> void:
	if _item == null:
		return
	_timer -= delta
	_anim = fmod(_anim + delta / 0.5, 1.0)
	queue_redraw()
	if _timer > 0.0:
		return
	if filter == null or _item == filter:
		if push_item(_item, grid_pos, grid_pos + direction):
			_item = null
		return
	var right := Vector2i(-direction.y, direction.x)
	if push_item(_item, grid_pos, grid_pos + right) or push_item(_item, grid_pos, grid_pos - right):
		_item = null


func _draw() -> void:
	data.draw_sheet(self, Vector2.ZERO, direction, int(_anim * data.frames) % data.frames)
	if filter != null:       # l'objet filtré est affiché sur le disque blanc
		DrawUtils.draw_item(self, Vector2(0, -GridManager.TILE_SIZE * 0.155), filter, GridManager.TILE_SIZE * 0.42)
