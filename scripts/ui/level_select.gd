extends Control
## ============================================================================
## LevelSelect : les 20 niveaux sur un seul écran, une ligne par chapitre.
## ============================================================================
## Les niveaux viennent du dossier data/levels (DataLoader). Un chapitre s'ouvre
## quand 4 niveaux du précédent sont réussis (SaveManager.is_chapter_unlocked).
## ============================================================================

const CHAPTERS: Array[String] = ["Premiers tris", "Carrefours", "Démontage", "Grand mélange"]
const COLORS: Array[Color] = [UiKit.GREEN, UiKit.BLUE, Color("8a63c9"), UiKit.AMBER]
const CARD := Vector2(262, 172)

var _levels := DataLoader.load_levels()


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = UiKit.DEEP
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var column := UiKit.vbox(22)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 40)
	add_child(column)
	column.add_child(_make_header())
	for chapter in range(1, CHAPTERS.size() + 1):
		column.add_child(_make_chapter(chapter))


func _make_header() -> Control:
	var row := UiKit.hbox(24)
	var back := JuicyButton.make("", UiKit.INK, 34, "back")
	back.custom_minimum_size = Vector2(84, 84)
	back.pressed.connect(Transition.go.bind("res://scenes/main_menu.tscn"))
	row.add_child(back)
	var title := UiKit.label("Niveaux", 56, UiKit.CREAM, true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	var total := 0
	for level in _levels:
		total += SaveManager.get_stars(level)
	row.add_child(UiKit.image(UiKit.star(true), 60))
	row.add_child(UiKit.label("%d / %d" % [total, _levels.size() * 3], 40, UiKit.CREAM, true))
	var reset := JuicyButton.make("", UiKit.RED, 30, "trash")
	reset.custom_minimum_size = Vector2(76, 76)
	reset.tooltip_text = "Effacer la progression"
	reset.pressed.connect(_ask_reset)
	row.add_child(reset)
	return row


func _make_chapter(chapter: int) -> Control:
	var unlocked := SaveManager.is_chapter_unlocked(chapter, _levels)
	var row := UiKit.hbox(20)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var head := UiKit.vbox(4)
	head.custom_minimum_size.x = 430
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(UiKit.label("Chapitre %d" % chapter, 26, COLORS[chapter - 1].lightened(0.25)))
	head.add_child(UiKit.label(CHAPTERS[chapter - 1], 44, UiKit.CREAM, true))
	if not unlocked:
		var missing := SaveManager.LEVELS_TO_UNLOCK - SaveManager.count_done(chapter - 1, _levels)
		head.add_child(UiKit.label("Encore %d %s à réussir au chapitre %d" % [missing, "niveaux" if missing > 1 else "niveau", chapter - 1], 22, Color(1, 1, 1, 0.65)))
	row.add_child(head)
	for level in _levels:
		if level.chapter == chapter:
			row.add_child(_make_card(level, unlocked))
	return row


func _make_card(level: LevelData, unlocked: bool) -> Control:
	var button := JuicyButton.make("", COLORS[level.chapter - 1])
	button.custom_minimum_size = CARD
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.disabled = not unlocked
	button.click_sound = "select"
	button.pressed.connect(func() -> void:
		EventBus.selected_level = level
		Transition.go("res://scenes/game.tscn"))
	var column := UiKit.vbox(0)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	column.offset_bottom = -16
	button.add_child(column)
	var ink := JuicyButton.text_color_for(COLORS[level.chapter - 1])
	if not unlocked:
		var lock := UiKit.image(UiKit.icon("lock"), 64)
		lock.modulate.a = 0.7
		column.add_child(lock)
		return button
	for line: Array in [[str(level.order), 54, true], [level.display_name, 22, false]]:
		var text := UiKit.label(line[0], line[1], ink, line[2])
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(text)
	var stars := UiKit.hbox(2)
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		stars.add_child(UiKit.image(UiKit.star(i < SaveManager.get_stars(level)), 38))
	column.add_child(stars)
	return button


# Effacer est irréversible : on demande confirmation.
func _ask_reset() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.14, 0.14, 0.75)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var panel := UiKit.panel(UiKit.CREAM, 36, 40)
	center.add_child(panel)
	var column := UiKit.vbox(24)
	panel.add_child(column)
	column.add_child(UiKit.label("Effacer toute la progression ?", 40, UiKit.INK, true))
	column.add_child(UiKit.label("Étoiles, records et constructions seront perdus définitivement.", 26, UiKit.MUTED))
	var row := UiKit.hbox(18)
	row.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(row)
	var keep := JuicyButton.make("Garder", UiKit.GREEN, 30)
	keep.pressed.connect(shade.queue_free)
	row.add_child(keep)
	var erase := JuicyButton.make("Effacer", UiKit.RED, 30)
	erase.pressed.connect(func() -> void:
		SaveManager.reset_progress()
		Transition.go("res://scenes/level_select.tscn"))
	row.add_child(erase)
