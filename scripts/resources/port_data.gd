class_name PortData
extends Resource
## Une entrée ou une sortie d'une machine à ports.
## Coordonnées données dans l'orientation de base (sortie vers la DROITE) ;
## BuildingData.oriented_cell / oriented_side appliquent la rotation.

@export var cell: Vector2i = Vector2i.ZERO   ## Case de la machine qui porte le port (0,0 = haut-gauche).
@export var side: Vector2i = Vector2i.LEFT   ## Côté du port, vers l'extérieur.
@export var item: ItemData                   ## Seul objet qui passe par ce port.
