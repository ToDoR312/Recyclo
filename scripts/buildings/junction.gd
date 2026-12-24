class_name Junction
extends Building
## ============================================================================
## Junction : croisement. Un objet ressort toujours par le côté OPPOSÉ.
## ============================================================================
## Quatre emplacements indépendants, un par côté d'entrée : un flux bouché sur un
## axe ne bloque pas l'autre.
## ============================================================================

const TRANSIT := 0.25   ## Temps de traversée (secondes).

var _items: Dictionary[Vector2i, ItemData] = {}    # côté d'entrée -> objet
var _timers: Dictionary[Vector2i, float] = {}      # côté d'entrée -> temps restant


func reset_state() -> void:
	_items.clear()
	_timers.clear()


func can_accept(_item: ItemData, from_pos: Vector2i) -> bool:
	return not _items.has(from_pos - grid_pos)


func accept(item: ItemData, from_pos: Vector2i) -> void:
	_items[from_pos - grid_pos] = item
	_timers[from_pos - grid_pos] = TRANSIT


func tick(delta: float) -> void:
	for side: Vector2i in _items.keys():     # keys() = copie : on peut effacer en boucle
		_timers[side] -= delta
		if _timers[side] <= 0.0 and push_item(_items[side], grid_pos, grid_pos - side):
			_items.erase(side)
