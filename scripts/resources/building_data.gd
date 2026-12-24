class_name BuildingData
extends Resource
## ============================================================================
## BuildingData : la fiche d'un type de bâtiment (un fichier dans data/buildings/).
## ============================================================================
## Elle contient les RÉGLAGES (taille, recette, ports, image). L'ÉTAT d'un
## bâtiment posé (stocks, objets en transit) est dans la classe Building.
##
## ROTATION
##   `size`, `cell` et `side` sont donnés pour la direction DROITE. Les fonctions
##   oriented_* les tournent par quarts de tour horaires (DROITE = 0, BAS = 1,
##   GAUCHE = 2, HAUT = 3).
##
## PLANCHE D'IMAGES (`sheet`)
##   Une ligne par orientation (dans l'ordre ci-dessus), une colonne par image de
##   l'animation. Chaque image est un carré de max(size) + 0,8 case.
## ============================================================================

const ART_PPC := 160.0       ## Pixels par case dans les rendus Blender.
const SHEET_MARGIN := 0.8    ## Marge totale (ombre, hauteur) autour de l'empreinte, en cases.

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var scene: PackedScene                ## Scène instanciée à la pose.
@export var size: Vector2i = Vector2i.ONE     ## Empreinte en cases.
@export var rotatable: bool = true
@export var recipe: RecipeData                ## Machines uniquement.
@export var speed: float = 1.0                ## Convoyeur : cases/s. Machine : multiplicateur.
@export var input_ports: Array[PortData] = []
@export var output_ports: Array[PortData] = []

@export_group("Image")
@export var sheet: Texture2D
@export var frames: int = 1
@export var icon: Texture2D                   ## Image du bouton de construction.


## Nombre de quarts de tour horaires pour une direction.
func rotation_steps(direction: Vector2i) -> int:
	if not rotatable:
		return 0
	return maxi([Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP].find(direction), 0)


## Taille de l'empreinte une fois tournée.
func oriented_size(direction: Vector2i) -> Vector2i:
	return Vector2i(size.y, size.x) if rotation_steps(direction) % 2 == 1 else size


## Case locale -> case relative au coin haut-gauche de l'empreinte tournée.
func oriented_cell(local_cell: Vector2i, direction: Vector2i) -> Vector2i:
	var cell := local_cell
	var current := size
	for i in rotation_steps(direction):
		cell = Vector2i(current.y - 1 - cell.y, cell.x)   # quart de tour horaire
		current = Vector2i(current.y, current.x)
	return cell


## Côté local -> côté réel.
func oriented_side(local_side: Vector2i, direction: Vector2i) -> Vector2i:
	var side := local_side
	for i in rotation_steps(direction):
		side = Vector2i(-side.y, side.x)
	return side


## Toutes les cases occupées si le bâtiment est posé en `origin`.
func footprint(origin: Vector2i, direction: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var s := oriented_size(direction)
	for x in s.x:
		for y in s.y:
			result.append(origin + Vector2i(x, y))
	return result


## Dessine une image de la planche, centrée sur `center` (centre de l'empreinte).
func draw_sheet(canvas: CanvasItem, center: Vector2, direction: Vector2i, frame: int, tint := Color.WHITE) -> void:
	var cells := maxi(size.x, size.y) + SHEET_MARGIN
	var px := cells * ART_PPC
	var region := Rect2(frame * px, rotation_steps(direction) * px, px, px)
	var world := Vector2.ONE * cells * GridManager.TILE_SIZE
	canvas.draw_texture_rect_region(sheet, Rect2(center - world / 2.0, world), region, tint)
