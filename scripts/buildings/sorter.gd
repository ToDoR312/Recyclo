class_name Sorter
extends Building
## ============================================================================
## Sorter : trieur. Laisse passer UN type d'objet tout droit, dévie les autres.
## ============================================================================
##   DoubleSorter (trieur double) hérite de cette classe.
##   - Entrée : par l'arrière uniquement.
##   - `filter` : l'objet choisi continue TOUT DROIT.
##   - Les autres sortent par les CÔTÉS (droite du sens de marche d'abord, puis gauche).
## Le filtre se choisit en cliquant sur le trieur (voir SorterPopup) ; il est
## enregistré avec la construction.
## ============================================================================

const TRANSIT := 0.2
const LINGER := 1.2           ## L'animation continue ce temps après le dernier objet.

var filter: ItemData = null:
	set(value):
		filter = value
		if is_node_ready():
			_show_filter()

@onready var _filter_icon: Sprite2D = $FilterIcon

var _item: ItemData = null
var _timer := 0.0
var _busy := 0.0              # Temps restant avant que l'animation s'arrête.


func _ready() -> void:
	super()
	_show_filter()


# L'objet filtré est affiché sur le disque blanc.
func _show_filter() -> void:
	_filter_icon.visible = filter != null
	if filter != null:
		_filter_icon.texture = filter.icon


## Réglages enregistrés avec la construction (voir Building.get_options).
func get_options() -> Dictionary:
	return {} if filter == null else {"filter": filter.resource_path}


func set_options(options: Dictionary) -> void:
	filter = load(options.filter) if options.has("filter") else null


func reset_state() -> void:
	_item = null
	_timer = 0.0


func can_accept(_new_item: ItemData, from_pos: Vector2i) -> bool:
	return _item == null and from_pos == grid_pos - direction


func accept(item: ItemData, _from_pos: Vector2i) -> void:
	_item = item
	_timer = TRANSIT
	_busy = LINGER


func tick(delta: float) -> void:
	if _item == null:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	if _goes_straight():
		if push_item(_item, grid_pos, grid_pos + direction):
			_item = null
		return
	_push_others()


# Sans filtre, tout passe tout droit. Redéfinie par DoubleSorter.
func _goes_straight() -> bool:
	return filter == null or _item == filter


# Les objets qui ne vont pas tout droit. Redéfinie par DoubleSorter.
func _push_others() -> void:
	var right := Vector2i(-direction.y, direction.x)
	if push_item(_item, grid_pos, grid_pos + right) or push_item(_item, grid_pos, grid_pos - right):
		_item = null


func _process(delta: float) -> void:
	_busy = maxf(_busy - delta * grid.speed, 0.0)
	advance_anim(delta, _busy > 0.0)
