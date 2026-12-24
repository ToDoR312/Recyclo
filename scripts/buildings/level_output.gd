class_name LevelOutput
extends Building
## ============================================================================
## LevelOutput : caisse d'expédition, imposée par le niveau.
## ============================================================================
## N'accepte QUE l'objet demandé, et seulement jusqu'à la quantité demandée. Tout
## autre objet est refusé et bloque donc le convoyeur qui l'amène.
## Le niveau est réussi quand TOUTES les sorties sont remplies (voir LevelManager).
## ============================================================================

## Un objet vient d'être livré, ou le compteur a été remis à zéro.
signal progress_changed(output: LevelOutput)

var index := 0            ## Rang de la sortie dans LevelData.outputs (ligne d'objectif de GameUI).
var item: ItemData
var required := 0
var delivered := 0

@onready var _counter: Counter = $Counter


func configure(terminal: LevelTerminal) -> void:
	item = terminal.items[0]
	required = terminal.counts[0]
	_counter.position += Vector2(direction) * GridManager.TILE_SIZE * 0.1
	_counter.set_item(item)
	_show_count()


func is_complete() -> bool:
	return delivered >= required


func reset_state() -> void:
	delivered = 0
	_show_count()
	progress_changed.emit(self)


func can_accept(new_item: ItemData, _from_pos: Vector2i) -> bool:
	return new_item == item and delivered < required


func accept(_new_item: ItemData, _from_pos: Vector2i) -> void:
	delivered += 1
	play_bump(0.14)
	_show_count()
	progress_changed.emit(self)


func _show_count() -> void:
	_counter.set_text("%d/%d" % [delivered, required], is_complete())
