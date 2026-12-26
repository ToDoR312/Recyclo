class_name Building
extends Node2D
## ============================================================================
## Building : classe de BASE de tous les bâtiments posés sur la grille.
## ============================================================================
## HÉRITAGE
##   Building
##    ├── Conveyor     convoyeur (droit ou virage)
##    ├── Machine      toute machine à recette
##    ├── Splitter     séparateur        ├── Junction  croisement
##    ├── Sorter       trieur            └── (hérite de Sorter) DoubleSorter
##    ├── Warehouse    entrepôt
##    ├── LevelInput   entrée du niveau  └── LevelOutput  sortie du niveau
##
## LE CONTRAT DE TRANSFERT (le cœur du système)
##   Pour faire passer un objet d'un bâtiment A à un bâtiment B :
##       B.can_accept(objet, case_de_A)  -> B a-t-il de la place, de ce côté-là ?
##       B.accept(objet, case_de_A)      -> B prend l'objet
##   Tout le monde respecte ce contrat, donc tout se branche sur tout.
##   `from_pos` est la case de l'émetteur qui TOUCHE le récepteur.
##   La fonction push_item() ci-dessous fait les deux appels d'un coup.
##
## SCÈNES (scenes/buildings/)
##   Chaque classe a sa scène. Nœuds communs, lus ici :
##     Body         image fixe (Sprite2D)
##     MovingPart   pièces mobiles (Sprite2D), seulement si le bâtiment est animé
##     Connectors   socle avec quatre départs de tapis (croisement, séparateur, trieurs,
##                  entrepôt), affiché dans la couche des tapis : les rails se suivent
##   Les images affichées dans l'éditeur sont un exemple : en jeu, elles viennent de
##   la fiche du bâtiment (data.sheet et data.anim_path).
##
## AFFICHAGE
##   Le nœud est placé au CENTRE de l'empreinte : agrandir `scale` fait donc
##   rebondir le bâtiment sur place (voir play_drop, play_bump).
## ============================================================================

const ANIM_RAMP := 3.0                        ## Accélération des pièces mobiles (par seconde).

var data: BuildingData                        ## Fiche du bâtiment.
var grid_pos: Vector2i                        ## Coin haut-gauche de l'empreinte tournée.
var direction: Vector2i = Vector2i.RIGHT      ## Orientation (sens de sortie).
var grid: GridManager                         ## Pour trouver les voisins.
var locked: bool = false                      ## Vrai pour les entrées/sorties : non supprimable.

@onready var _body: Sprite2D = $Body
@onready var _moving_part: Sprite2D = get_node_or_null("MovingPart")
@onready var _connectors: Sprite2D = get_node_or_null("Connectors")

var _tween: Tween                             # Animation de rebond en cours.
var _anim := 0.0                              # Position dans la boucle d'animation (0 à 1).
var _anim_speed := 0.0                        # Vitesse actuelle de l'animation (0 = arrêtée).


## Une classe fille qui a sa propre _ready() doit appeler super().
func _ready() -> void:
	_show_body()
	if _moving_part != null:
		data.request_anim(direction)
	if _connectors != null:                   # « Z as Relative » est décoché dans la scène
		_connectors.z_index = Conveyor.belt_layer(grid_pos.y)


# Affiche l'image fixe correspondant à la fiche et à l'orientation.
func _show_body() -> void:
	_body.texture = data.sheet
	_body.region_rect = data.sheet_region(direction)


# Affiche l'image des pièces mobiles correspondant à _anim.
func _show_moving_part() -> void:
	_moving_part.texture = data.get_anim_sheet(direction)
	if _moving_part.texture == null:          # planche encore en chargement
		return
	var region := data.anim_region(direction, _anim)
	var area := data.anim_area(direction)
	_moving_part.region_rect = region
	_moving_part.position = area.position * GridManager.TILE_SIZE
	_moving_part.scale = area.size * GridManager.TILE_SIZE / region.size


## Appelée par GridManager.place(), avant l'ajout à la scène.
func setup(p_data: BuildingData, p_pos: Vector2i, p_direction: Vector2i, p_grid: GridManager) -> void:
	data = p_data
	grid_pos = p_pos
	direction = p_direction
	grid = p_grid
	position = (Vector2(grid_pos) + Vector2(data.oriented_size(direction)) / 2.0) * GridManager.TILE_SIZE
	z_index = _get_layer()


# Les bâtiments hauts passent devant les objets (couche LAYER_ITEMS) et devant ceux des
# lignes du dessus : plus la base est basse à l'écran, plus la couche est élevée.
func _get_layer() -> int:
	return GridManager.LAYER_ITEMS + 1 + grid_pos.y + data.oriented_size(direction).y


## --- À redéfinir dans les classes filles --------------------------------------

## Remet l'état de départ (retour à la construction).
func reset_state() -> void:
	pass

## Un pas de simulation. Appelée par GridManager, uniquement en phase RUN.
func tick(_delta: float) -> void:
	pass

func can_accept(_item: ItemData, _from_pos: Vector2i) -> bool:
	return false

func accept(_item: ItemData, _from_pos: Vector2i) -> void:
	pass

## Un bâtiment voisin vient d'être posé, retiré ou réorienté (appelée par GridManager).
func neighbour_changed() -> void:
	pass

## Réglages du joueur à enregistrer avec la construction (filtres des trieurs).
func get_options() -> Dictionary:
	return {}

func set_options(_options: Dictionary) -> void:
	pass


## --- Outils communs --------------------------------------------------------------

## Tente de donner `item` au bâtiment de la case `to`. `from` = ma case de contact.
func push_item(item: ItemData, from: Vector2i, to: Vector2i) -> bool:
	var target := grid.get_building_at(to)
	if target == null or not target.can_accept(item, from):
		return false
	target.accept(item, from)
	grid.touch()          # signale qu'il se passe quelque chose (détection de blocage)
	return true


func get_cells() -> Array[Vector2i]:
	return data.footprint(grid_pos, direction)

## Case réelle d'un port, rotation appliquée.
func get_port_cell(port: PortData) -> Vector2i:
	return grid_pos + data.oriented_cell(port.cell, direction)

## Côté réel d'un port, rotation appliquée.
func get_port_side(port: PortData) -> Vector2i:
	return data.oriented_side(port.side, direction)


## Fait avancer l'animation des pièces mobiles. À appeler dans _process : elle suit
## ainsi la fréquence de l'écran, pas celle de la simulation. La vitesse monte et
## descend progressivement, comme un moteur : pas de départ ni d'arrêt brusque.
func advance_anim(delta: float, active: bool) -> void:
	var target := float(grid.speed) if active and grid.running else 0.0
	_anim_speed = move_toward(_anim_speed, target, delta * ANIM_RAMP * grid.speed)
	if _anim_speed > 0.0:
		_anim = fmod(_anim + delta * _anim_speed / data.anim_time, 1.0)
		_show_moving_part()


## --- Animations ---------------------------------------------------------------------

## Pose : le bâtiment tombe, s'écrase, puis reprend sa forme (ressort).
func play_drop(delay := 0.0) -> void:
	scale = Vector2(1.35, 1.35)
	modulate.a = 0.0
	_restart_tween()
	_tween.tween_interval(delay)
	_tween.tween_property(self, "modulate:a", 1.0, 0.05)
	_tween.parallel().tween_property(self, "scale", Vector2(1.12, 0.82), 0.09).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Petit rebond (fin de fabrication, livraison, voisin posé à côté).
func play_bump(strength := 0.08) -> void:
	if _tween != null and _tween.is_running():
		return
	_restart_tween()
	_tween.tween_property(self, "scale", Vector2(1.0 + strength, 1.0 - strength), 0.06)
	_tween.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Suppression : gonfle un peu puis disparaît, et libère le nœud.
func play_remove() -> void:
	_restart_tween()
	_tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.05)
	_tween.tween_property(self, "scale", Vector2.ZERO, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_tween.tween_callback(queue_free)


func _restart_tween() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
