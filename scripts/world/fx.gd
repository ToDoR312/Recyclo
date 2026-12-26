class_name Fx
extends Node2D
## ============================================================================
## Fx : tous les effets visuels du monde (poussière, éclats, vapeur, texte volant).
## ============================================================================
## Écoute les événements du jeu et y répond par une image ET un son. Les autres
## scripts n'ont donc pas à s'occuper des effets.
## Chaque effet est une petite scène de scenes/effects/, à usage unique, supprimée une
## fois terminée. Vitesse, couleur, durée... se règlent dans ces scènes ; ce script ne
## fixe que ce qui dépend de la situation (position, quantité).
## ============================================================================

const DUST: PackedScene = preload("res://scenes/effects/dust.tscn")
const PUFF: PackedScene = preload("res://scenes/effects/puff.tscn")
const SPARKS: PackedScene = preload("res://scenes/effects/sparks.tscn")
const STEAM: PackedScene = preload("res://scenes/effects/steam.tscn")
const RING: PackedScene = preload("res://scenes/effects/ring.tscn")
const FLOATING_TEXT: PackedScene = preload("res://scenes/effects/floating_text.tscn")
const RING_RADIUS := 100.0          ## Rayon du cercle dessiné dans ring.tscn.

@onready var grid: GridManager = get_node("../GridManager")


func _ready() -> void:
	grid.machine_finished.connect(_on_machine_finished)


## Pose d'un bâtiment : anneau de poussière au sol, plus gros si le bâtiment est grand.
func place_dust(building: Building) -> void:
	var size := Vector2(building.data.oriented_size(building.direction)) * GridManager.TILE_SIZE
	var p := _burst(DUST, building.position + Vector2(0, size.y * 0.1))
	p.amount = 10 + int(size.x * size.y / 2600.0)
	p.emission_rect_extents = size * 0.42
	_ring(building.position, size.length() * 0.5)


## Suppression : éclats gris.
func remove_puff(pos: Vector2) -> void:
	_burst(PUFF, pos)


## Livraison : étincelles dorées et « +1 ».
func delivery(pos: Vector2, complete: bool) -> void:
	var p := _burst(SPARKS, pos)
	if complete:
		p.amount = 40
		p.initial_velocity_max = 420.0
		_ring(pos, 150.0, Color("4fb95b"))
	_floating_text(pos + Vector2(0, -50), tr("OK !") if complete else "+1", complete)


# Fin d'un cycle : bouffée de vapeur au-dessus de la machine.
func _on_machine_finished(machine: Machine) -> void:
	_burst(STEAM, machine.position + Vector2(0, -30))
	Sfx.play("craft", randf_range(0.92, 1.1), -9.0)


# Crée un jet de particules, qui se supprime à la fin.
func _burst(scene: PackedScene, pos: Vector2) -> CPUParticles2D:
	var p: CPUParticles2D = scene.instantiate()
	p.position = pos
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


# Onde circulaire qui s'agrandit et s'efface.
func _ring(pos: Vector2, radius: float, color := Color(1, 1, 1, 0.8)) -> void:
	var ring: Line2D = RING.instantiate()
	var ratio := radius / RING_RADIUS
	ring.default_color = color
	ring.position = pos
	ring.scale = Vector2.ONE * ratio * 0.6
	ring.width /= ratio             # l'échelle agrandit aussi le trait : on compense
	add_child(ring)
	var tween := create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector2.ONE * ratio * 1.25, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(ring, "modulate:a", 0.0, 0.3)
	tween.tween_property(ring, "width", 1.0 / ratio, 0.3)
	tween.chain().tween_callback(ring.queue_free)


func _floating_text(pos: Vector2, text: String, big: bool) -> void:
	var label: Label = FLOATING_TEXT.instantiate()
	label.text = text
	if big:
		label.add_theme_font_size_override("font_size", 64)
		label.add_theme_color_override("font_color", Color.WHITE)
	add_child(label)
	label.reset_size()
	label.position = pos - label.size / 2.0
	label.pivot_offset = label.size / 2.0
	label.scale = Vector2(0.3, 0.3)
	var tween := create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "position:y", label.position.y - 60.0, 0.7).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.2)
	tween.tween_callback(label.queue_free)
