class_name PortBadges
extends Node2D
## Nœud « Ports » de machine.tscn : pastilles indiquant l'objet attendu ou produit à
## chaque port. Leur nombre et leur place dépendent de la fiche de la machine, elles
## sont donc dessinées. Un nœud à part permet de les garder au-dessus de l'image.

@onready var _machine: Machine = get_parent()


func _draw() -> void:
	Machine.draw_ports(self, _machine.data, Vector2.ZERO, _machine.direction)
