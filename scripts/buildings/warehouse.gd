class_name Warehouse
extends Building
## ============================================================================
## Warehouse : entrepôt. Garde les objets en attente et évite les bouchons.
## ============================================================================
## Se branche comme un convoyeur : entrée par l'arrière et les côtés, sortie devant.
## Les objets ressortent dans leur ordre d'arrivée. Quand la suite de la chaîne est
## bouchée, ils s'accumulent ici (jusqu'à CAPACITY) au lieu de bloquer la ligne.
## Le nœud Counter affiche le nombre d'objets en stock.
## ============================================================================

const CAPACITY := 40          ## Objets stockés au maximum.
const INTERVAL := 0.28        ## Temps entre deux sorties (le débit d'un convoyeur).

var _items: Array[ItemData] = []
var _cooldown := 0.0

@onready var _counter: Counter = $Counter


func _ready() -> void:
	super()
	_show_count()


func reset_state() -> void:
	_items.clear()
	_cooldown = 0.0
	_show_count()


func can_accept(_item: ItemData, from_pos: Vector2i) -> bool:
	return from_pos != grid_pos + direction and _items.size() < CAPACITY


func accept(item: ItemData, _from_pos: Vector2i) -> void:
	if _items.is_empty():
		_cooldown = INTERVAL
	_items.append(item)
	_show_count()


func tick(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _items.is_empty() or _cooldown > 0.0:
		return
	if push_item(_items[0], grid_pos, grid_pos + direction):
		_items.pop_front()
		_cooldown = INTERVAL
		_show_count()


# L'étiquette montre le prochain objet à sortir et la quantité en stock.
func _show_count() -> void:
	_counter.visible = not _items.is_empty()
	if not _items.is_empty():
		_counter.set_item(_items[0])
		_counter.set_text(str(_items.size()))
