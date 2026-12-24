class_name WinPanel
extends Control
## ============================================================================
## WinPanel : écran de réussite. Étoiles une à une, confettis, niveau suivant.
## ============================================================================

const CONFETTI: Array[Color] = [UiKit.GREEN, UiKit.AMBER, UiKit.RED, UiKit.BLUE, UiKit.TEXT]

var _shade := ColorRect.new()
var _panel: PanelContainer = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_shade.color = Color(0.05, 0.14, 0.14, 0.6)
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	EventBus.level_completed.connect(_show_result)
	EventBus.phase_changed.connect(func(phase: int) -> void:
		if phase == EventBus.Phase.BUILD:
			_close())


func _show_result(stars: int, cells: int) -> void:
	Sfx.play("win")
	_throw_confetti()
	# On laisse voir la dernière livraison avant d'ouvrir le panneau.
	await get_tree().create_timer(0.9).timeout
	if not visible:              # le joueur est déjà revenu à la construction
		return
	var levels := DataLoader.load_levels()
	var level := EventBus.selected_level if EventBus.selected_level != null else levels[0]
	visible = true
	_shade.modulate.a = 0.0
	create_tween().tween_property(_shade, "modulate:a", 1.0, 0.25)

	_panel = UiKit.panel(UiKit.PANEL, 40, 44)
	add_child(_panel)
	var column := UiKit.vbox(18)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(column)
	var title := UiKit.label("Niveau réussi", 60, UiKit.TEXT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var row := UiKit.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	var slots: Array[TextureRect] = []
	for i in 3:
		var slot := UiKit.image(UiKit.star(false), 170 if i == 1 else 140)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(slot)
		slots.append(slot)

	var next_goal := ""
	if stars == 2:
		next_goal = "3 étoiles : %d cases ou moins" % level.three_star_cells
	elif stars == 1:
		next_goal = "2 étoiles : %d cases ou moins" % level.two_star_cells
	var summary := UiKit.label("%d cases occupées   ·   record : %d" % [cells, SaveManager.get_best(level)], 30)
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(summary)
	if next_goal != "":
		var hint := UiKit.label(next_goal, 26, UiKit.MUTED)
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(hint)

	var buttons := UiKit.hbox(18)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(buttons)
	var menu := JuicyButton.make("Niveaux", UiKit.SLOT, 32, "grid")
	menu.pressed.connect(func() -> void: Transition.go("res://scenes/level_select.tscn"))
	buttons.add_child(menu)
	var again := JuicyButton.make("Améliorer", UiKit.BLUE, 32, "undo")
	again.pressed.connect(func() -> void: EventBus.run_toggle_requested.emit())
	buttons.add_child(again)
	var following := _next_level(level, levels)
	if following != null:
		var next := JuicyButton.make("Suivant", UiKit.GREEN, 40, "play")
		next.pressed.connect(func() -> void:
			EventBus.selected_level = following
			Transition.go("res://scenes/game.tscn"))
		buttons.add_child(next)

	_panel.reset_size()
	_panel.position = (size - _panel.size) / 2.0
	UiKit.pop_in(_panel)
	Sfx.play("popup")
	await get_tree().create_timer(0.35).timeout
	for i in stars:
		if _panel == null:       # le joueur a déjà quitté l'écran
			return
		_land_star(slots[i], i)
		await get_tree().create_timer(0.32).timeout


# Une étoile tombe sur son emplacement, de plus en plus aiguë.
func _land_star(slot: TextureRect, index: int) -> void:
	var star := UiKit.image(UiKit.star(true), slot.size.x)
	star.size = slot.size
	star.pivot_offset = slot.size / 2.0
	star.scale = Vector2(2.6, 2.6)
	star.rotation = -0.7
	star.modulate.a = 0.0
	slot.add_child(star)
	var tween := star.create_tween()
	tween.tween_property(star, "modulate:a", 1.0, 0.06)
	tween.parallel().tween_property(star, "scale", Vector2(0.85, 0.85), 0.16).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(star, "rotation", 0.0, 0.16)
	tween.tween_callback(func() -> void:
		Sfx.play("star", 1.0 + 0.19 * index)
		_spark(star.global_position + slot.size / 2.0))
	tween.tween_property(star, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Le niveau suivant, si son chapitre est ouvert.
func _next_level(level: LevelData, levels: Array[LevelData]) -> LevelData:
	for other in levels:
		if other.order == level.order + 1 and SaveManager.is_chapter_unlocked(other.chapter, levels):
			return other
	return null


func _spark(pos: Vector2) -> void:
	var p := _particles(pos, 24, 0.6)
	p.color = Color("ffd34e")
	p.spread = 180.0
	p.initial_velocity_min = 200.0
	p.initial_velocity_max = 620.0
	p.damping_min = 500.0
	p.damping_max = 900.0
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.4


# Deux canons à confettis, dans les coins bas de l'écran.
func _throw_confetti() -> void:
	visible = true
	_shade.modulate.a = 0.0
	for side: int in [0, 1]:
		for color in CONFETTI:
			var p := _particles(Vector2(size.x * side, size.y), 26, 3.2)
			p.texture = preload("res://assets/ui/confetti.png")
			p.color = color
			p.direction = Vector2(0.55 if side == 0 else -0.55, -1.0)
			p.spread = 24.0
			p.initial_velocity_min = 900.0
			p.initial_velocity_max = 1900.0
			p.gravity = Vector2(0, 1100)
			p.damping_min = 200.0
			p.damping_max = 420.0
			p.angle_max = 360.0
			p.angular_velocity_min = -500.0
			p.angular_velocity_max = 500.0
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.3


func _particles(pos: Vector2, amount: int, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = preload("res://assets/ui/dot.png")
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 0.95
	p.gravity = Vector2.ZERO
	p.z_index = 5
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


func _close() -> void:
	visible = false
	if _panel != null:
		_panel.queue_free()
		_panel = null
