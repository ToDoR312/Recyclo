extends Control
## ============================================================================
## LevelSelect : choix du niveau, UNE PAGE PAR CHAPITRE.
## ============================================================================
## CHANGER DE PAGE : flèches de l'écran, onglets du bas, touches gauche / droite ou
## molette. La nouvelle page glisse depuis le côté où l'on va (_go_to).
##
## Chaque carte montre le plan du niveau (LevelPreview), son nom et ses étoiles.
## Les niveaux viennent du dossier data/levels (DataLoader). Un chapitre s'ouvre
## quand 4 niveaux du précédent sont réussis (SaveManager.is_chapter_unlocked).
## ============================================================================

const CHAPTERS: Array[String] = ["Premiers tris", "Carrefours", "Démontage", "Grand mélange"]
const COLORS: Array[Color] = [UiKit.GREEN, UiKit.BLUE, Color("8a63c9"), UiKit.AMBER]
const CARD := Vector2(300, 470)

var _levels := DataLoader.load_levels()
var _chapter := 1                         # Page affichée.
var _stage := Control.new()               # Zone où glissent les pages.
var _page: Control = null                 # Page actuelle.
var _title := UiKit.label("", 64, UiKit.TEXT, true)
var _subtitle := UiKit.label("", 30, UiKit.MUTED)
var _stars := UiKit.label("", 40, UiKit.TEXT, true)
var _tabs: Array[JuicyButton] = []
var _previous: JuicyButton
var _next: JuicyButton


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_background()
	_build_header()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_previous = _build_arrow("back", Control.PRESET_CENTER_LEFT, -1)
	_next = _build_arrow("forward", Control.PRESET_CENTER_RIGHT, 1)
	_build_tabs()
	_chapter = _first_page()
	_show_page(0)


# On revient sur le chapitre du dernier niveau joué ; sinon, sur le dernier ouvert.
func _first_page() -> int:
	if EventBus.selected_level != null:
		return EventBus.selected_level.chapter
	var last := 1
	for chapter in range(1, CHAPTERS.size() + 1):
		if SaveManager.is_chapter_unlocked(chapter, _levels):
			last = chapter
	return last


## --- Éléments fixes -------------------------------------------------------------------

func _build_background() -> void:
	var picture := TextureRect.new()
	picture.texture = preload("res://assets/ui/title.png")
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(picture)
	var shade := ColorRect.new()
	shade.color = Color(UiKit.RECESS, 0.86)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)


func _build_header() -> void:
	var row := UiKit.hbox(28)
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, 44)
	add_child(row)
	var back := JuicyButton.make("", UiKit.SLOT, 34, "exit")
	back.custom_minimum_size = Vector2(84, 84)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.tooltip_text = "Écran titre"
	back.pressed.connect(Transition.go.bind("res://scenes/main_menu.tscn"))
	row.add_child(back)
	var names := UiKit.vbox(-6)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(_subtitle)
	names.add_child(_title)
	row.add_child(names)
	row.add_child(UiKit.image(UiKit.star(true), 64))
	row.add_child(_stars)
	var reset := JuicyButton.make("", UiKit.RED, 30, "trash")
	reset.custom_minimum_size = Vector2(76, 76)
	reset.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	reset.tooltip_text = "Effacer la progression"
	reset.pressed.connect(_ask_reset)
	row.add_child(reset)


func _build_arrow(icon_name: String, preset: Control.LayoutPreset, step: int) -> JuicyButton:
	var button := JuicyButton.make("", UiKit.SLOT, 36, icon_name)
	button.custom_minimum_size = Vector2(84, 130)
	button.pressed.connect(func() -> void: _go_to(_chapter + step))
	add_child(button)
	button.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, 28)
	return button


func _build_tabs() -> void:
	var row := UiKit.hbox(16)
	add_child(row)
	for chapter in range(1, CHAPTERS.size() + 1):
		var tab := JuicyButton.make(str(chapter), UiKit.SLOT, 34)
		tab.custom_minimum_size = Vector2(110, 76)
		if not SaveManager.is_chapter_unlocked(chapter, _levels):
			tab.text = ""
			tab.icon = UiKit.icon("lock")
			tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tab.add_theme_constant_override("icon_max_width", 36)
		tab.pressed.connect(func() -> void: _go_to(chapter))
		row.add_child(tab)
		_tabs.append(tab)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 44)


## --- Pages ---------------------------------------------------------------------------------

func _go_to(chapter: int) -> void:
	if chapter == _chapter or chapter < 1 or chapter > CHAPTERS.size():
		return
	var side := signi(chapter - _chapter)
	_chapter = chapter
	Sfx.play("whoosh", 1.35, -8.0)
	_show_page(side)


# Construit la page du chapitre. `side` : côté d'arrivée (1 = droite, -1 = gauche,
# 0 = première ouverture, les cartes apparaissent sur place).
func _show_page(side: int) -> void:
	var old := _page
	var unlocked := SaveManager.is_chapter_unlocked(_chapter, _levels)
	_page = Control.new()
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_page)
	var row := UiKit.hbox(24)
	_page.add_child(row)
	var stars := 0
	for level in _levels:
		if level.chapter == _chapter:
			row.add_child(_make_card(level, unlocked))
			stars += SaveManager.get_stars(level)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	row.offset_top += 20
	row.offset_bottom += 20

	_subtitle.text = "Chapitre %d" % _chapter
	_subtitle.add_theme_color_override("font_color", COLORS[_chapter - 1].lightened(0.25))
	_title.text = CHAPTERS[_chapter - 1]
	_stars.text = "%d / %d" % [stars, row.get_child_count() * 3]
	if not unlocked:
		var missing := SaveManager.LEVELS_TO_UNLOCK - SaveManager.count_done(_chapter - 1, _levels)
		_subtitle.text += " : encore %d %s à réussir au chapitre %d" % [missing, "niveaux" if missing > 1 else "niveau", _chapter - 1]
	for i in _tabs.size():
		_tabs[i].set_color(COLORS[i] if i == _chapter - 1 else UiKit.SLOT)
	_previous.visible = _chapter > 1
	_next.visible = _chapter < CHAPTERS.size()

	if side == 0:
		await get_tree().process_frame       # la taille des cartes est connue après une image
		for i in row.get_child_count():
			UiKit.pop_in(row.get_child(i), 0.06 * i, 0.8)
		return
	# L'ancienne page sort d'un côté pendant que la nouvelle entre de l'autre.
	var width := get_viewport_rect().size.x
	_page.position.x = width * side
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_page, "position:x", 0.0, 0.45)
	if old != null:
		tween.tween_property(old, "position:x", -width * side, 0.45)
		tween.chain().tween_callback(old.queue_free)


func _make_card(level: LevelData, unlocked: bool) -> Control:
	var done := SaveManager.get_stars(level)
	var button := JuicyButton.make("", UiKit.PANEL)
	button.custom_minimum_size = CARD
	button.disabled = not unlocked
	button.click_sound = "select"
	button.tilt = 0.6
	button.pressed.connect(func() -> void:
		EventBus.selected_level = level
		Transition.go("res://scenes/game.tscn"))
	var column := UiKit.vbox(6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	column.offset_bottom = -26
	button.add_child(column)

	var number := UiKit.label(str(level.order), 54, COLORS[level.chapter - 1].lightened(0.2), true)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(number)
	if unlocked:
		var preview := LevelPreview.make(level)
		preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(preview)
	else:
		var holder := CenterContainer.new()
		holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lock := UiKit.image(UiKit.icon("lock"), 90)
		lock.modulate.a = 0.45
		holder.add_child(lock)
		column.add_child(holder)
	var title := UiKit.label(level.display_name, 26, UiKit.TEXT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var stars := UiKit.hbox(4)
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		stars.add_child(UiKit.image(UiKit.star(i < done), 58))
	column.add_child(stars)
	return button


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		_go_to(_chapter + 1)
	elif event.is_action_pressed("ui_left"):
		_go_to(_chapter - 1)
	elif event.is_action_pressed("cancel"):
		Transition.go("res://scenes/main_menu.tscn")


# La molette arrive ici, et pas dans _unhandled_input : cet écran couvre toute la fenêtre.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_go_to(_chapter + 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_go_to(_chapter - 1)


## --- Remise à zéro ------------------------------------------------------------------------------

# Effacer est irréversible : on demande confirmation.
func _ask_reset() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.1, 0.1, 0.75)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var panel := UiKit.panel(UiKit.PANEL, 36, 40)
	center.add_child(panel)
	var column := UiKit.vbox(24)
	panel.add_child(column)
	column.add_child(UiKit.label("Effacer toute la progression ?", 40, UiKit.TEXT, true))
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
