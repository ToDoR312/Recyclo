extends Control
## ============================================================================
## LevelSelect : choix du niveau, UNE PAGE PAR CHAPITRE.
## ============================================================================
## CHANGER DE PAGE : flèches de l'écran, onglets du bas, touches gauche / droite ou
## molette. La nouvelle page glisse depuis le côté où l'on va (_go_to).
##
## Chaque carte montre le plan du niveau (LevelPreview), son nom et ses étoiles.
## SCÈNES : level_select.tscn contient tout ce qui est fixe (titre, flèches, onglets,
## confirmation). Seules les pages sont créées en jeu, car elles dépendent des niveaux :
## ChapterPage (scenes/ui/chapter_page.tscn) remplie de LevelCard.
##
## Les niveaux viennent du dossier data/levels (DataLoader). Un chapitre s'ouvre
## quand 4 niveaux du précédent sont réussis (SaveManager.is_chapter_unlocked).
## ============================================================================

const CHAPTERS: Array[String] = ["Premiers tris", "Carrefours", "Démontage", "Grand mélange",
	"Électronique", "Sur roues", "Flux tendus", "Longues chaînes", "Grands ensembles", "Mégausines"]
const COLORS: Array[Color] = [UiKit.GREEN, UiKit.BLUE, Color("8a63c9"), UiKit.AMBER,
	UiKit.TEAL, Color("e2553d"), Color("d9689a"), Color("4f7fd6"), Color("b07a3c"), Color("c23b5e")]
const PAGE: PackedScene = preload("res://scenes/ui/chapter_page.tscn")
const CARD: PackedScene = preload("res://scenes/ui/components/level_card.tscn")

var _levels := DataLoader.load_levels()
var _chapter := 1                         # Page affichée.
var _page: Control = null                 # Page actuelle.

@onready var _stage: Control = $Stage     # Zone où glissent les pages.
@onready var _title: Label = %Title
@onready var _subtitle: Label = %Subtitle
@onready var _stars: Label = %StarCount
@onready var _tabs: HBoxContainer = $Tabs


func _ready() -> void:
	$ConfirmReset.hide()
	for i in CHAPTERS.size():
		if not SaveManager.is_chapter_unlocked(i + 1, _levels):
			_lock_tab(_tabs.get_child(i))
	_chapter = _first_page()
	_show_page(0)


# Chapitre fermé : un cadenas remplace le numéro de l'onglet.
func _lock_tab(tab: JuicyButton) -> void:
	tab.text = ""
	tab.icon = UiKit.icon("lock")
	tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tab.add_theme_constant_override("icon_max_width", 36)


# On revient sur le chapitre du dernier niveau joué ; sinon, sur le dernier ouvert.
func _first_page() -> int:
	if EventBus.selected_level != null:
		return EventBus.selected_level.chapter
	var last := 1
	for chapter in range(1, CHAPTERS.size() + 1):
		if SaveManager.is_chapter_unlocked(chapter, _levels):
			last = chapter
	return last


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
	_page = PAGE.instantiate()
	_stage.add_child(_page)
	var row: HBoxContainer = _page.get_node("Cards")
	var stars := 0
	for level in _levels:
		if level.chapter == _chapter:
			var card: LevelCard = CARD.instantiate()
			row.add_child(card)
			card.setup(level, unlocked, COLORS[_chapter - 1])
			stars += SaveManager.get_stars(level)

	_subtitle.text = tr("Chapitre %d") % _chapter
	_subtitle.add_theme_color_override("font_color", COLORS[_chapter - 1].lightened(0.25))
	_title.text = CHAPTERS[_chapter - 1]
	_stars.text = "%d / %d" % [stars, row.get_child_count() * 3]
	if not unlocked:
		var missing := SaveManager.LEVELS_TO_UNLOCK - SaveManager.count_done(_chapter - 1, _levels)
		var message := tr(" : encore %d niveaux à réussir au chapitre %d") if missing > 1 else tr(" : encore %d niveau à réussir au chapitre %d")
		_subtitle.text += message % [missing, _chapter - 1]
	for i in CHAPTERS.size():
		_tabs.get_child(i).set_color(COLORS[i] if i == _chapter - 1 else UiKit.SLOT)
	$Previous.visible = _chapter > 1
	$Next.visible = _chapter < CHAPTERS.size()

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


## --- Boutons (reliés dans l'éditeur, onglet Nœud > Signaux) --------------------------

func _on_back_pressed() -> void:
	Transition.go("res://scenes/main_menu.tscn")


func _on_previous_pressed() -> void:
	_go_to(_chapter - 1)


func _on_next_pressed() -> void:
	_go_to(_chapter + 1)


# Effacer est irréversible : on demande confirmation.
func _on_reset_pressed() -> void:
	$ConfirmReset.show()


func _on_keep_pressed() -> void:
	$ConfirmReset.hide()


func _on_erase_pressed() -> void:
	SaveManager.reset_progress()
	Transition.go("res://scenes/level_select.tscn")
