@tool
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
## UTILISATION (dans l'éditeur)
##   Ajouter un nœud « JuicyButton » à une scène, puis régler dans l'inspecteur :
##   Text, Icon, Base Color, Click Sound et Tilt. Le signal `pressed` se relie dans
##   l'onglet Nœud > Signaux.
##   `@tool` : le script tourne aussi dans l'éditeur, le bouton y a donc son aspect
##   final. Les ressorts et les sons, eux, ne fonctionnent qu'en jeu.
## ============================================================================

const STIFFNESS := 520.0
const DAMPING := 17.0
const COLOR_STATES: Array[String] = ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color",
	"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color"]
const STYLE_STATES: Array[String] = ["normal", "hover", "pressed", "hover_pressed", "disabled"]
const DEPTH := 9             ## Hauteur de la tranche, en pixels.

## Couleur de la touche. La tranche et l'état survolé en sont déduits.
@export var base_color := UiKit.TEAL:
	set(value):
		base_color = value
		if is_node_ready():
			_apply_color()
## Son joué au clic (fichier de assets/audio). Vide = muet : pour un bouton dont
## l'action a déjà son propre son.
@export var click_sound := "click"
## Inclinaison au survol (0 = ne se penche pas).
@export_range(0.0, 2.0) var tilt := 1.0

var _scale := 1.0
var _velocity := 0.0
var _angle := 0.0
var _angle_velocity := 0.0
var _tilt_side := 1.0        # Penche à gauche ou à droite, au hasard à chaque survol.


func _init() -> void:
	focus_mode = Control.FOCUS_NONE         # la barre d'espace reste au jeu
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _ready() -> void:
	_apply_color()
	if Engine.is_editor_hint():             # dans l'éditeur : l'aspect seulement
		set_process(false)
		return
	mouse_entered.connect(_on_hover)
	button_down.connect(func() -> void: kick(-3.2))
	pressed.connect(func() -> void:
		if click_sound != "":
			Sfx.play(click_sound, _size_pitch() * randf_range(0.97, 1.03))
		kick(2.4))


# L'éditeur enregistre une scène : on retire d'abord les styles calculés, sinon ils
# seraient recopiés dans le fichier .tscn. Ils sont remis juste après.
func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		for state: String in COLOR_STATES + ["font_disabled_color", "icon_disabled_color"]:
			remove_theme_color_override(state)
		for state: String in STYLE_STATES:
			remove_theme_stylebox_override(state)
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		_apply_color()


## Change la couleur (et recalcule la tranche, le survol, l'état grisé).
func set_color(color: Color) -> void:
	base_color = color


func _apply_color() -> void:
	var color := base_color
	var text_color := text_color_for(color)
	for state: String in COLOR_STATES:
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


# Un grand bouton sonne plus grave qu'un petit, comme un objet plus lourd :
# 1,08 pour une hauteur de 50 pixels, 0,8 à partir de 250 pixels.
func _size_pitch() -> float:
	return remap(clampf(size.y, 50.0, 250.0), 50.0, 250.0, 1.08, 0.8)


func _on_hover() -> void:
	if disabled:
		return
	_tilt_side = 1.0 if randf() > 0.5 else -1.0
	kick(1.2)
	Sfx.play("hover", _size_pitch() * randf_range(0.97, 1.04), -8.0)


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
