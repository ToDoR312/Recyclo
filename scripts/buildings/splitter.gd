class_name Splitter
extends Building
## ============================================================================
## Splitter : séparateur. Répartit un flux à tour de rôle entre ses voisins.
## ============================================================================
## Reçoit par n'importe quel côté, un objet à la fois. Le ressort par le prochain
## côté libre dans l'ordre droite, bas, gauche, haut (jamais par le côté d'arrivée).
## Avec 2 sorties : moitié / moitié. Avec 3 sorties : un tiers chacune.
## Si une sortie est bouchée, elle est sautée : la répartition n'est alors plus égale.
## ============================================================================

const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const TRANSIT := 0.2          ## Temps de traversée (secondes).

var _item: ItemData = null    # Objet détenu (null = libre).
var _from := Vector2i.ZERO    # Côté d'arrivée.
var _next := 0                # Prochaine direction à essayer.
var _timer := 0.0
var _anim := 0.0


func reset_state() -> void:
	_item = null
	_next = 0
	_timer = 0.0
	queue_redraw()


func can_accept(_new_item: ItemData, _from_pos: Vector2i) -> bool:
	return _item == null


func accept(item: ItemData, from_pos: Vector2i) -> void:
	_item = item
	_from = from_pos - grid_pos
	_timer = TRANSIT


func tick(delta: float) -> void:
	if _item == null:
		return
	_timer -= delta
	_anim = fmod(_anim + delta / 0.4, 1.0)
	queue_redraw()
	if _timer > 0.0:
		return
	for i in 4:
		var index := (_next + i) % 4
		if DIRECTIONS[index] != _from and push_item(_item, grid_pos, grid_pos + DIRECTIONS[index]):
			_item = null
			_next = (index + 1) % 4
			return


func _draw() -> void:
	data.draw_sheet(self, Vector2.ZERO, direction, int(_anim * data.frames) % data.frames)
