class_name ItemData
extends Resource
## Un type d'objet transporté (déchet, matière ou produit). Un fichier par objet
## dans data/items/. Les bâtiments comparent directement ces ressources entre elles.

@export var id: StringName          ## Identifiant interne (ex. &"can").
@export var display_name: String    ## Nom affiché.
@export var icon: Texture2D         ## Rendu Blender 256x256.
