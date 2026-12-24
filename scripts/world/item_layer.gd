class_name ItemLayer
extends Node2D
## Dessine TOUS les objets en transit, au-dessus des tapis et sous les machines.
## Un seul nœud pour tous les objets : un objet qui passe d'une case à l'autre n'est
## jamais recouvert par le tapis voisin, et les objets « entrent » sous les machines.

@onready var grid: GridManager = get_node("../GridManager")


func _ready() -> void:
	z_index = 5


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	for building in grid.get_buildings():
		if building is Conveyor:
			building.draw_items(self)
