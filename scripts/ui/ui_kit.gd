class_name UiKit
extends RefCounted
## ============================================================================
## UiKit : l'identité visuelle de l'interface (couleurs, polices, panneaux).
## ============================================================================
## Tout est `static` : UiKit.panel(), UiKit.label("Texte", 32)... Changer une
## couleur ici la change dans tout le jeu.
## ============================================================================

# Palette « atelier de recyclage » : panneaux vert sapin, texte clair, accents vifs
# repris des machines (vert des bennes, ambre des convoyeurs).
const PANEL := Color("17383a")        ## Fond des panneaux.
const EDGE := Color("2f7a6b")         ## Liseré des panneaux.
const RECESS := Color("0f282b")       ## Fond en retrait (recettes, curseurs).
const SLOT := Color("2f6f68")         ## Cases d'objets et boutons neutres.
const TEXT := Color("eef8f1")         ## Texte principal.
const MUTED := Color("9dc6b9")        ## Texte secondaire.
const INK := Color("1f2a3a")          ## Contours et boutons sombres.
const GREEN := Color("4fb95b")
const TEAL := Color("1fa38a")
const AMBER := Color("f5a623")
const RED := Color("e2553d")
const BLUE := Color("3c8ddb")

const BOLD: Font = preload("res://assets/fonts/fredoka_600.ttf")
const REGULAR: Font = preload("res://assets/fonts/fredoka_500.ttf")
const ICONS := "res://assets/ui/"


## Thème appliqué à la racine de chaque écran.
static func theme() -> Theme:
	var t := Theme.new()
	t.default_font = REGULAR
	t.default_font_size = 26
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("panel", "PanelContainer", box(PANEL))
	# Curseurs des réglages.
	var groove := StyleBoxFlat.new()
	groove.bg_color = RECESS
	groove.set_corner_radius_all(9)
	groove.content_margin_top = 9
	groove.content_margin_bottom = 9
	var fill := groove.duplicate() as StyleBoxFlat
	fill.bg_color = TEAL
	t.set_stylebox("slider", "HSlider", groove)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	for state: String in ["grabber", "grabber_highlight"]:
		t.set_icon(state, "HSlider", load(ICONS + "grabber.svg"))
	return t


## Panneau arrondi avec une ombre courte.
static func box(color: Color, radius := 26, padding := 24) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(padding)
	if color == PANEL:
		s.border_color = EDGE
		s.set_border_width_all(4)
	s.shadow_color = Color(0.05, 0.12, 0.13, 0.35)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 6)
	s.anti_aliasing_size = 1.2
	return s


static func panel(color := PANEL, radius := 26, padding := 24) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(color, radius, padding))
	return p


static func label(text: String, size := 26, color := TEXT, bold := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", BOLD)
	return l


## Image de côté `size`.
static func image(texture: Texture2D, size: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = texture
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func icon(icon_name: String) -> Texture2D:
	return load(ICONS + icon_name + ".svg")


static func star(on: bool) -> Texture2D:
	return load(ICONS + ("star.png" if on else "star_off.png"))


static func hbox(separation := 12) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", separation)
	return b


static func vbox(separation := 12) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", separation)
	return b


## Apparition : le contrôle grandit avec un dépassement élastique.
static func pop_in(control: Control, delay := 0.0, from := 0.6) -> void:
	control.pivot_offset = control.size / 2.0
	control.scale = Vector2.ONE * from
	control.modulate.a = 0.0
	var tween := control.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(control, "modulate:a", 1.0, 0.12)
	tween.parallel().tween_property(control, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
