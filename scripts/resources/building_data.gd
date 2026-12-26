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
## IMAGES
##   `sheet` : une image FIXE par orientation, l'une sous l'autre (carrés de
##   max(size) + 0,8 case).
##   `anim_path` : planche de la seule zone qui BOUGE, `anim_frames` images par
##   orientation. `anim_areas[orientation]` indique où la poser sur l'image fixe
##   (position = centre par rapport au bâtiment, size = taille, en cases) et
##   `anim_tops[orientation]` où commencent ses images dans la planche.
##   Ces planches sont lourdes : c'est un CHEMIN, et non une texture, pour ne charger
##   que celles du niveau en cours (request_anim / release_anim, voir LevelManager).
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
@export var connectors: Texture2D             ## Socle de tapis sous le bâtiment (null = aucun). Pour le fantôme.
@export var anim_path: String                 ## Début du nom des planches (« ..._anim », suivi de _0 à _3). Vide = pas d'animation.
@export var anim_frames: int = 64             ## Images par boucle.
@export var anim_columns: int = 8             ## Images par ligne dans la planche.
@export var anim_areas: Array[Rect2] = []     ## Une zone par orientation.
@export var anim_time: float = 1.0            ## Durée d'une boucle, en secondes.
@export var icon: Texture2D                   ## Image du bouton de construction.

var _anim_sheets: Dictionary[int, Texture2D] = {}   # Orientation -> planche (null = en chargement).


## Fichier de la planche d'une orientation (0 = droite, 1 = bas, 2 = gauche, 3 = haut).
func _anim_file(direction: Vector2i) -> String:
	return "%s_%d.webp" % [anim_path, rotation_steps(direction)]


## Charge en arrière-plan la planche de cette orientation, sans figer le jeu. Seules les
## orientations posées sont chargées : une grande usine tient ainsi en mémoire.
func request_anim(direction: Vector2i) -> void:
	var steps := rotation_steps(direction)
	if anim_path != "" and not _anim_sheets.has(steps):
		_anim_sheets[steps] = null
		ResourceLoader.load_threaded_request(_anim_file(direction))


## La planche si elle est prête, null sinon (seule l'image fixe est alors visible).
func get_anim_sheet(direction: Vector2i) -> Texture2D:
	var steps := rotation_steps(direction)
	if _anim_sheets.get(steps) == null and _anim_sheets.has(steps):
		var file := _anim_file(direction)
		if ResourceLoader.load_threaded_get_status(file) == ResourceLoader.THREAD_LOAD_LOADED:
			_anim_sheets[steps] = ResourceLoader.load_threaded_get(file)
	return _anim_sheets.get(steps)


## Libère la mémoire des planches (en quittant un niveau).
func release_anim() -> void:
	for direction: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		get_anim_sheet(direction)          # termine un chargement éventuellement prêt
	_anim_sheets.clear()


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


## Zone de l'image fixe (`sheet`) pour une orientation, en pixels.
func sheet_region(direction: Vector2i) -> Rect2:
	var px := (maxi(size.x, size.y) + SHEET_MARGIN) * ART_PPC
	return Rect2(0, rotation_steps(direction) * px, px, px)


## Zone à afficher dans la planche animée à l'avancement `phase` (de 0 à 1), en pixels.
## UNE seule image nette à la fois : un fondu entre deux images ferait apparaître
## les pièces en double, comme un flou de mouvement.
func anim_region(direction: Vector2i, phase: float) -> Rect2:
	var steps := rotation_steps(direction)
	var frame := int(phase * anim_frames) % anim_frames
	var pixels := (anim_areas[steps].size * ART_PPC).round()
	@warning_ignore("integer_division")
	return Rect2(Vector2(frame % anim_columns, frame / anim_columns) * pixels, pixels)


## Place de cette zone sur le bâtiment, en cases (position = centre).
func anim_area(direction: Vector2i) -> Rect2:
	return anim_areas[rotation_steps(direction)]


## Dessine l'image fixe, centrée sur `center` : utilisée par le fantôme de pose.
func draw_sheet(canvas: CanvasItem, center: Vector2, direction: Vector2i, tint := Color.WHITE) -> void:
	var source := sheet_region(direction)
	var world := source.size * GridManager.TILE_SIZE / ART_PPC
	canvas.draw_texture_rect_region(sheet, Rect2(center - world / 2.0, world), source, tint)
