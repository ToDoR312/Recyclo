class_name Fx
extends Node2D
## ============================================================================
## Fx : tous les effets visuels du monde (poussière, éclats, vapeur, texte volant).
## ============================================================================
## Écoute les événements du jeu et y répond par une image ET un son. Les autres
## scripts n'ont donc pas à s'occuper des effets.
## Chaque effet est un CPUParticles2D à usage unique, supprimé une fois terminé.
## ============================================================================

const DOT: Texture2D = preload("res://assets/ui/dot.png")      ## Rond doux.

@onready var grid: GridManager = get_node("../GridManager")


func _ready() -> void:
	z_index = 60
	grid.machine_finished.connect(_on_machine_finished)


## Pose d'un bâtiment : anneau de poussière au sol, plus gros si le bâtiment est grand.
func place_dust(building: Building) -> void:
	var size := Vector2(building.data.oriented_size(building.direction)) * GridManager.TILE_SIZE
	var p := _burst(building.position + Vector2(0, size.y * 0.1), 10 + int(size.x * size.y / 2600.0), Color(0.93, 0.9, 0.82, 0.75), 0.45)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = size * 0.42
	p.initial_velocity_min = 70.0
	p.initial_velocity_max = 190.0
	p.scale_amount_min = 0.25
	p.scale_amount_max = 0.6
	_ring(building.position, size.length() * 0.5)


## Suppression : éclats gris.
func remove_puff(pos: Vector2) -> void:
	var p := _burst(pos, 12, Color(0.3, 0.36, 0.43, 0.8), 0.4)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 260.0
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.4


## Livraison : étincelles dorées et « +1 ».
func delivery(pos: Vector2, complete: bool) -> void:
	var p := _burst(pos, 40 if complete else 12, Color("ffd34e"), 0.6)
	p.initial_velocity_min = 140.0
	p.initial_velocity_max = 420.0 if complete else 260.0
	p.gravity = Vector2(0, 500)
	p.scale_amount_min = 0.1
	p.scale_amount_max = 0.28
	_floating_text(pos + Vector2(0, -50), "OK !" if complete else "+1", complete)
	if complete:
		_ring(pos, 150.0, Color("4fb95b"))


# Fin d'un cycle : bouffée de vapeur au-dessus de la machine.
func _on_machine_finished(machine: Machine) -> void:
	var p := _burst(machine.position + Vector2(0, -30), 6, Color(1, 1, 1, 0.55), 0.7)
	p.direction = Vector2.UP
	p.spread = 35.0
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 130.0
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.6
	Sfx.play("craft", randf_range(0.92, 1.1), -9.0)


# Crée un jet de particules unique avec les réglages communs.
func _burst(pos: Vector2, amount: int, color: Color, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = DOT
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 0.95
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.damping_min = 200.0
	p.damping_max = 400.0
	p.color = color
	var curve := Curve.new()             # chaque particule rétrécit jusqu'à disparaître
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	p.scale_amount_curve = curve
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


# Onde circulaire qui s'agrandit et s'efface.
func _ring(pos: Vector2, radius: float, color := Color(1, 1, 1, 0.8)) -> void:
	var ring := Line2D.new()
	for i in 33:
		ring.add_point(Vector2.from_angle(TAU * i / 32.0) * radius)
	ring.width = 10.0
	ring.default_color = color
	ring.position = pos
	ring.scale = Vector2(0.6, 0.6)
	add_child(ring)
	var tween := create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector2(1.25, 1.25), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(ring, "modulate:a", 0.0, 0.3)
	tween.tween_property(ring, "width", 1.0, 0.3)
	tween.chain().tween_callback(ring.queue_free)


func _floating_text(pos: Vector2, text: String, big: bool) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 64 if big else 44)
	label.add_theme_color_override("font_color", Color("ffd34e") if not big else Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color("1f2a3a"))
	label.add_theme_constant_override("outline_size", 14)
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
