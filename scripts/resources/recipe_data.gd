class_name RecipeData
extends Resource
## Recette d'une machine : des objets d'entrée, des objets de sortie, une durée.
## Les tableaux sont PARALLÈLES : input_counts[i] est la quantité de input_items[i].

@export var input_items: Array[ItemData] = []
@export var input_counts: Array[int] = []
@export var output_items: Array[ItemData] = []
@export var output_counts: Array[int] = []
@export var craft_time: float = 1.0     ## Durée d'un cycle, en secondes.
