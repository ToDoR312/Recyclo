class_name LevelData
extends Resource
## ============================================================================
## LevelData : la définition complète d'un niveau (un fichier dans data/levels/).
## ============================================================================
## Pour créer un niveau : dupliquer un .tres, changer `order` et le contenu.
## Il apparaît automatiquement dans le menu. Aucun code à écrire.
## ============================================================================

@export var order: int = 1                          ## Numéro du niveau (1 à 50).
@export var revision: int = 1                       ## À augmenter si le plan du niveau change (repart sans ancien score).
@export var chapter: int = 1                        ## Chapitre (1 à 10).
@export var display_name: String
@export_multiline var tip: String                   ## Conseil affiché par le robot (vide = rien).
@export var grid_size: Vector2i = Vector2i(6, 6)
@export var obstacles: Array[Vector2i] = []         ## Cases non constructibles.
@export var inputs: Array[LevelTerminal] = []
@export var outputs: Array[LevelTerminal] = []
@export var available_buildings: Array[BuildingData] = []

@export_group("Étoiles")
@export var three_star_cells: int = 0               ## 3 étoiles si cases occupées <= cette valeur.
@export var two_star_cells: int = 0                 ## 2 étoiles si cases occupées <= cette valeur.


## Nombre d'étoiles pour une solution occupant `cells` cases (1 au minimum).
func stars_for(cells: int) -> int:
	if cells <= three_star_cells:
		return 3
	return 2 if cells <= two_star_cells else 1


## Objets pouvant circuler dans ce niveau (choix proposés par le trieur) :
## ceux des entrées, plus tout ce que les machines disponibles peuvent en tirer.
func possible_items() -> Array[ItemData]:
	var result: Array[ItemData] = []
	for terminal in inputs:
		for item in terminal.items:
			if item not in result:
				result.append(item)
	var found_new := true
	while found_new:      # on recommence tant qu'une machine ajoute un nouvel objet
		found_new = false
		for data in available_buildings:
			if data.recipe == null:
				continue
			if not data.recipe.input_items.all(func(i: ItemData) -> bool: return i in result):
				continue
			for item in data.recipe.output_items:
				if item not in result:
					result.append(item)
					found_new = true
	return result
