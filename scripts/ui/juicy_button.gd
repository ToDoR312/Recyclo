class_name JuicyButton
extends Button
## ============================================================================
## JuicyButton : LE bouton du jeu, en forme de touche de clavier.
## ============================================================================
## SENSATIONS
##   - Survol : le bouton grossit et se penche, avec un ressort, et un petit clic.
##   - Appui : la touche s'enfonce réellement (la face descend sur sa tranche).
##   - Relâchement : elle rebondit.
##
## LE RESSORT
##   À chaque image : accélération = (cible - valeur) × RAIDEUR - vitesse × AMORTI.
##   C'est ce qui donne le dépassement puis le retour, au lieu d'une animation
##   figée : le bouton réagit bien même si la souris entre et sort très vite.
##
## UTILISATION
##   var b := JuicyButton.make("Jouer", UiKit.GREEN)
##   b.pressed.connect(ma_fonction)
## ============================================================================

const STIFFNESS := 520.0
const DAMPING := 17.0
const DEPTH := 9             ## Hauteur de la tranche, en pixels.

var base_color := UiKit.TEAL
var click_sound := "click"
var tilt := 1.0              ## 0 = ne se penche pas au survol.

var _scale := 1.0
var _velocity := 0.0
var _angle := 0.0
var _angle_velocity := 0.0
var _tilt_side := 1.0        # Penche à gauche ou à droite, au hasard à chaque survol.


static func make(p_text: String, color := UiKit.TEAL, font_size := 32, icon_name := "") -> JuicyButton:
	var b := JuicyButton.new()
	b.text = p_text
	b.base_color = color
	b.add_theme_font_size_override("font_size", font_size)
	if icon_name != "":
		b.icon = UiKit.icon(icon_name)
		b.add_theme_constant_override("icon_max_width", int(font_size * 1.15))
		b.add_theme_constant_override("h_separation", 14)
		if p_text == "":
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


func _init() -> void:
	focus_mode = Control.FOCUS_NONE         # la barre d'espace reste au jeu
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _ready() -> void:
	add_theme_font_override("font", UiKit.BOLD)
	set_color(base_color)
	mouse_entered.connect(_on_hover)
	button_down.connect(func() -> void: kick(-3.2))
	pressed.connect(func() -> void:
		Sfx.play(click_sound, randf_range(0.96, 1.05))
		kick(2.4))


## Change la couleur (et recalcule la tranche, le survol, l'état grisé).
func set_color(color: Color) -> void:
	base_color = color
	var text_color := text_color_for(color)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color"]:
		add_theme_color_override(state, text_color)
	add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.6))
	add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.6))
	add_theme_stylebox_override("normal", _key(color, false))
	add_theme_stylebox_override("hover", _key(color.lightened(0.1), false))
	add_theme_stylebox_override("pressed", _key(color.darkened(0.04), true))
	add_theme_stylebox_override("hover_pressed", _key(color.lightened(0.05), true))
	add_theme_stylebox_override("disabled", _key(Color("3a5a58"), true))


## Texte sombre sur fond clair, blanc sinon.
static func text_color_for(color: Color) -> Color:
	return UiKit.INK if color.get_luminance() > 0.62 else Color.WHITE


# Fond de la touche ; `down` = enfoncée (la face descend de DEPTH - 2 pixels).
func _key(color: Color, down: bool) -> KeyStyle:
	return KeyStyle.make(color, DEPTH, down)


## Donne une impulsion au ressort (positive = gonfle, négative = écrase).
func kick(strength: float) -> void:
	_velocity += strength


func _on_hover() -> void:
	if disabled:
		return
	_tilt_side = 1.0 if randf() > 0.5 else -1.0
	kick(1.2)
	Sfx.play("hover", randf_range(0.95, 1.08), -10.0)


func _process(delta: float) -> void:
	delta = minf(delta, 1.0 / 30.0)          # reste stable même si l'affichage ralentit
	var hovering := is_hovered() and not disabled
	var target := 1.07 if hovering else 1.0
	if button_pressed and not toggle_mode:
		target = 0.95
	_velocity += ((target - _scale) * STIFFNESS - _velocity * DAMPING) * delta
	_scale += _velocity * delta
	var target_angle := 0.022 * _tilt_side * tilt if hovering else 0.0
	_angle_velocity += ((target_angle - _angle) * STIFFNESS - _angle_velocity * DAMPING) * delta
	_angle += _angle_velocity * delta
	pivot_offset = size / 2.0
	scale = Vector2.ONE * _scale
	rotation = _angle
