class_name DoubleSorter
extends Sorter
## ============================================================================
## DoubleSorter : trieur double. Deux filtres, trois sorties.
## ============================================================================
##   - `filter` (hérité)  : cet objet continue TOUT DROIT.
##   - `filter_right`     : cet objet sort à DROITE du sens de marche (goulotte bleue).
##   - tout le reste sort à GAUCHE.
## Un seul trieur double remplace donc deux trieurs simples pour trois objets.
## Les deux filtres se choisissent dans SorterPopup.
## ============================================================================

var filter_right: ItemData = null:
	set(value):
		filter_right = value
		if is_node_ready():
			_show_filter()

@onready var _right_icon: Sprite2D = $RightIcon


# Deux images côte à côte : tout droit en haut, à droite en bas.
func _show_filter() -> void:
	super()
	_right_icon.visible = filter_right != null
	if filter_right != null:
		_right_icon.texture = filter_right.icon


# Tout passe tout droit seulement si AUCUN des deux filtres n'est choisi.
func _goes_straight() -> bool:
	return _item == filter or (filter == null and filter_right == null)


func _push_others() -> void:
	var right := Vector2i(-direction.y, direction.x)
	var side := right if _item == filter_right else -right
	if push_item(_item, grid_pos, grid_pos + side):
		_item = null


func get_options() -> Dictionary:
	var options := super()
	if filter_right != null:
		options["filter_right"] = filter_right.resource_path
	return options


func set_options(options: Dictionary) -> void:
	super(options)
	filter_right = load(options.filter_right) if options.has("filter_right") else null
