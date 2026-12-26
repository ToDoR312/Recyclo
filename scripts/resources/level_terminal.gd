class_name LevelTerminal
extends Resource
## Une entrée ou une sortie imposée par le niveau, posée derrière le mur.
##
## ENTRÉE : `items` et `counts` sont parallèles. Un seul objet = flux simple ;
##          plusieurs = flux mélangé, distribué à tour de rôle, ou par lots (`by_batch`).
## SORTIE : un seul objet, `counts[0]` = quantité à livrer.

@export var cell: Vector2i = Vector2i.ZERO        ## Case HORS de la grille.
@export var direction: Vector2i = Vector2i.RIGHT  ## Sens de circulation des objets.
@export var items: Array[ItemData] = []
@export var counts: Array[int] = []
@export var rate: float = 1.0                     ## Objets par seconde (entrées).
@export var by_batch := false                       ## Entrée : un type après l\'autre au lieu de mélangés.


## Quantité totale, tous objets confondus.
func total() -> int:
	var sum := 0
	for n in counts:
		sum += n
	return sum
