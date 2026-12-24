class_name GameUI
extends CanvasLayer
## ============================================================================
## GameUI : l'interface pendant un niveau. Construite en code dans _ready().
## ============================================================================
##   Haut gauche : nom du niveau, objectifs (une ligne par sortie)
##   Haut droite : cases occupées, seuils d'étoiles, pause
##   Bas gauche  : annuler, rétablir, tout effacer      Bas centre : BuildBar
##   Bas droite  : vitesse, bouton Lancer / Arrêter     Gauche : robot conseiller
##
## Elle ne connaît ni la grille ni la simulation : tout passe par EventBus.
## ============================================================================

const SPEEDS: Array[int] = [1, 2, 4]

@onready var grid: GridManager = get_node("../World/GridManager")
@onready var pause_menu: PauseMenu = get_node("../PauseMenu")

var _root := Control.new()
var _level: LevelData
var _title := UiKit.label("", 34, UiKit.TEXT, true)
var _goals := UiKit.vbox(8)
var _goal_labels: Array[Label] = []               # Un compteur par sortie, dans l'ordre du niveau.
var _goal_icons: Array[TextureRect] = []
var _cells := UiKit.label("0", 44, UiKit.TEXT, true)
var _star_rows: Array[Control] = []
var _tools := UiKit.hbox(12)
var _run := JuicyButton.make("Lancer", UiKit.GREEN, 40, "play")
var _help := UiKit.label("", 20, Color(1, 1, 1, 0.85))
var _robot := RobotBubble.new()


func _ready() -> void:
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiKit.theme()
	add_child(_root)
	_build_goal_panel()
	_build_cells_panel()
	_build_bottom()
	_root.add_child(SorterPopup.new())
	_root.add_child(WinPanel.new())

	EventBus.level_loaded.connect(_on_level_loaded)
	EventBus.phase_changed.connect(_on_phase_changed)
	EventBus.delivery_changed.connect(_on_delivery_changed)
	EventBus.cells_used_changed.connect(_on_cells_changed)
	EventBus.simulation_stalled.connect(func() -> void:
		_robot.say("Plus rien ne bouge. Arrête la chaîne et cherche où les objets s'accumulent."))
	SaveManager.bindings_changed.connect(_refresh_help)


## --- Construction ---------------------------------------------------------------------

# Place un contrôle dans un coin, à `margin` pixels des bords.
func _dock(control: Control, preset: Control.LayoutPreset, margin := 28) -> void:
	_root.add_child(control)
	control.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, margin)
	# Le contrôle grandit vers l'intérieur de l'écran quand son contenu change.
	var right := preset in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT]
	var bottom := preset in [Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_CENTER_BOTTOM]
	var centered := preset in [Control.PRESET_CENTER_BOTTOM, Control.PRESET_CENTER_TOP]
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH if centered else (Control.GROW_DIRECTION_BEGIN if right else Control.GROW_DIRECTION_END)
	control.grow_vertical = Control.GROW_DIRECTION_BEGIN if bottom else Control.GROW_DIRECTION_END


func _build_goal_panel() -> void:
	var panel := UiKit.panel()
	var column := UiKit.vbox(12)
	panel.add_child(column)
	column.add_child(_title)
	column.add_child(_goals)
	_dock(panel, Control.PRESET_TOP_LEFT)


func _build_cells_panel() -> void:
	var panel := UiKit.panel()
	var column := UiKit.vbox(6)
	panel.add_child(column)
	var row := UiKit.hbox(10)
	row.add_child(UiKit.label("Cases", 26, UiKit.MUTED))
	_cells.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cells.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_cells)
	column.add_child(row)
	for stars: int in [3, 2]:
		var line := UiKit.hbox(2)
		for i in stars:
			line.add_child(UiKit.image(UiKit.star(true), 34))
		var limit := UiKit.label("", 26, UiKit.TEXT, true)
		limit.name = "Limit"
		limit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		limit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		limit.custom_minimum_size.x = 90
		line.add_child(limit)
		column.add_child(line)
		_star_rows.append(line)
	var pause := JuicyButton.make("", UiKit.INK, 34, "pause")
	pause.custom_minimum_size = Vector2(84, 84)
	pause.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pause.pressed.connect(func() -> void: pause_menu.open())
	var corner := UiKit.hbox(16)
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.add_child(panel)
	corner.add_child(pause)
	_dock(corner, Control.PRESET_TOP_RIGHT)


func _build_bottom() -> void:
	for tool: Array in [["undo", "Annuler (Ctrl+Z)", EventBus.undo_requested], ["redo", "Rétablir (Ctrl+Y)", EventBus.redo_requested], ["trash", "Tout effacer", EventBus.clear_requested]]:
		var button := JuicyButton.make("", UiKit.RED if tool[0] == "trash" else UiKit.INK, 32, tool[0])
		button.custom_minimum_size = Vector2(80, 80)
		button.tooltip_text = tool[1]
		var request: Signal = tool[2]
		button.pressed.connect(func() -> void: request.emit())
		_tools.add_child(button)
	_dock(_tools, Control.PRESET_BOTTOM_LEFT)

	var column := UiKit.vbox(14)
	var speeds := UiKit.hbox(8)
	speeds.alignment = BoxContainer.ALIGNMENT_CENTER
	var buttons: Array[JuicyButton] = []
	for speed in SPEEDS:
		var button := JuicyButton.make("x%d" % speed, UiKit.INK, 24)
		button.custom_minimum_size = Vector2(78, 58)
		button.pressed.connect(func() -> void:
			grid.speed = speed
			SaveManager.set_setting("speed", speed)
			_paint_speeds(buttons))
		buttons.append(button)
		speeds.add_child(button)
	_paint_speeds(buttons)
	column.add_child(speeds)
	_run.custom_minimum_size = Vector2(270, 104)
	_run.pressed.connect(func() -> void: EventBus.run_toggle_requested.emit())
	column.add_child(_run)
	_dock(column, Control.PRESET_BOTTOM_RIGHT)

	_dock(BuildBar.new(), Control.PRESET_CENTER_BOTTOM, 48)
	_help.add_theme_color_override("font_outline_color", UiKit.INK)
	_help.add_theme_constant_override("outline_size", 8)
	_dock(_help, Control.PRESET_CENTER_BOTTOM, 10)
	_dock(_robot, Control.PRESET_BOTTOM_LEFT, 28)
	_robot.offset_bottom = -214
	_robot.offset_top = -214


func _paint_speeds(buttons: Array[JuicyButton]) -> void:
	for i in buttons.size():
		buttons[i].set_color(UiKit.AMBER if SPEEDS[i] == SaveManager.get_setting("speed") else UiKit.INK)


## --- Réactions -----------------------------------------------------------------------------

func _on_level_loaded(level: LevelData) -> void:
	_level = level
	_title.text = "%d. %s" % [level.order, level.display_name]
	for terminal in level.outputs:
		var line := UiKit.hbox(12)
		var picture := UiKit.image(terminal.items[0].icon, 54)
		line.add_child(picture)
		var item_name := UiKit.label(terminal.items[0].display_name, 24)
		item_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(item_name)
		var count := UiKit.label("0 / %d" % terminal.counts[0], 30, UiKit.TEXT, true)
		count.custom_minimum_size.x = 90
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(count)
		_goals.add_child(line)
		_goal_labels.append(count)
		_goal_icons.append(picture)
	_star_rows[0].get_node("Limit").text = "max %d" % level.three_star_cells
	_star_rows[1].get_node("Limit").text = "max %d" % level.two_star_cells
	_refresh_help()
	if SaveManager.get_stars(level) == 0:
		_robot.say(level.tip)


func _on_phase_changed(phase: int) -> void:
	var building := phase == EventBus.Phase.BUILD
	_run.text = "Lancer" if building else "Arrêter"
	_run.icon = UiKit.icon("play" if building else "stop")
	_run.set_color(UiKit.GREEN if building else UiKit.RED)
	_run.kick(2.5)
	_tools.modulate.a = 1.0 if building else 0.35
	for button: JuicyButton in _tools.get_children():
		button.disabled = not building
	_help.visible = building
	if phase != EventBus.Phase.BUILD:
		_robot.hide_bubble()


func _on_delivery_changed(output: LevelOutput) -> void:
	var label := _goal_labels[output.index]
	label.text = "%d / %d" % [output.delivered, output.required]
	label.add_theme_color_override("font_color", UiKit.GREEN.lightened(0.25) if output.is_complete() else UiKit.TEXT)
	if output.delivered > 0:
		var picture := _goal_icons[output.index]
		picture.pivot_offset = picture.size / 2.0
		picture.scale = Vector2(1.4, 1.4)
		picture.create_tween().tween_property(picture, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_cells_changed(count: int) -> void:
	_cells.text = str(count)
	_cells.pivot_offset = _cells.size / 2.0
	_cells.scale = Vector2(1.18, 1.18)
	_cells.create_tween().tween_property(_cells, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _level != null:       # les rangées d'étoiles hors d'atteinte s'estompent
		_star_rows[0].modulate.a = 1.0 if count <= _level.three_star_cells else 0.35
		_star_rows[1].modulate.a = 1.0 if count <= _level.two_star_cells else 0.35


func _refresh_help() -> void:
	_help.text = "Clic gauche : poser / tracer     Clic droit : supprimer     %s : tourner     %s : pipette     %s : lancer" % [
		SaveManager.get_key_name("rotate_building"), SaveManager.get_key_name("pick_building"), SaveManager.get_key_name("toggle_run")]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_run"):
		_run.kick(-3.0)
		EventBus.run_toggle_requested.emit()
