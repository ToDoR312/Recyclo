class_name LevelInput
extends Building
## ============================================================================
## LevelInput : benne d'arrivée des déchets, imposée par le niveau.
## ============================================================================
## Fournit une quantité FINIE d'objets vers la case devant elle. Un objet n'est
## créé que si cette case l'accepte : aucune perte possible.
## FLUX MÉLANGÉ : avec plusieurs types, `_build_queue` les entrelace régulièrement
## (ex. 8 canettes + 4 téléphones : C T C C T C C T C C T C). L'ordre est toujours le même,
## un niveau se comporte donc à l'identique à chaque essai.
## PAR LOTS (terminal.by_batch) : tous les objets du premier type, puis tous ceux du
## deuxième, etc. Il faut alors stocker les premiers (Warehouse).
## ============================================================================

const COUNTER: PackedScene = preload("res://scenes/buildings/counter.tscn")

var terminal: LevelTerminal
var _queue: Array[ItemData] = []     # Ordre de sortie de tous les objets.
var _sent := 0                       # Nombre d'objets déjà sortis.
var _cooldown := 0.0


## Appelée par LevelManager après la pose.
func configure(p_terminal: LevelTerminal) -> void:
	terminal = p_terminal
	_build_queue()
	_add_counters()
	_show_remaining()


# Entrelacement : à chaque rang, on sort le type le plus « en retard » sur sa proportion.
func _build_queue() -> void:
	if terminal.by_batch:
		for i in terminal.items.size():
			for n in terminal.counts[i]:
				_queue.append(terminal.items[i])
		return
	var total := terminal.total()
	var sent: Array[int] = []
	sent.resize(terminal.items.size())
	for rank in total:
		var best := 0
		var best_late := -INF
		for i in terminal.items.size():
			var late := float(terminal.counts[i]) * (rank + 1) / total - sent[i]
			if late > best_late + 0.0001:
				best_late = late
				best = i
		sent[best] += 1
		_queue.append(terminal.items[best])


func reset_state() -> void:
	_sent = 0
	_cooldown = 0.0
	_show_remaining()


func tick(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _sent >= _queue.size():
		return
	if _cooldown > 0.0:
		grid.touch()      # l'attente entre deux objets n'est pas un blocage
		return
	if push_item(_queue[_sent], grid_pos, grid_pos + direction):
		_sent += 1
		_cooldown = 1.0 / terminal.rate
		play_bump(0.05)
		_show_remaining()


## Quantité restante d'un type d'objet.
func remaining(item: ItemData) -> int:
	return _queue.slice(_sent).count(item)


# Une étiquette par type d'objet, l'une sous l'autre.
func _add_counters() -> void:
	var tile := float(GridManager.TILE_SIZE)
	var n := terminal.items.size()
	for i in n:
		var counter: Counter = COUNTER.instantiate()
		counter.position = Vector2(-direction) * tile * 0.12 + Vector2(0, -tile * 0.2 + (i - (n - 1) / 2.0) * tile * 0.42)
		$Counters.add_child(counter)
		counter.set_item(terminal.items[i])


func _show_remaining() -> void:
	for i in $Counters.get_child_count():
		$Counters.get_child(i).set_text(str(remaining(terminal.items[i])))
