@tool
class_name UiKit
extends RefCounted
## ============================================================================
## UiKit : couleurs et petites fonctions partagées par les scripts d'interface.
## ============================================================================
## L'apparence est réglée dans assets/ui/recyclo_theme.tres (polices, panneaux,
## curseurs), modifiable dans l'éditeur de thème de Godot. Ce fichier contient
## seulement les couleurs que les scripts appliquent PENDANT le jeu (bouton
## sélectionné, compteur rempli...) et les couleurs de dessin.
## `@tool` : le script fonctionne aussi dans l'éditeur, où les boutons l'utilisent.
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

const ICONS := "res://assets/ui/"


static func icon(icon_name: String) -> Texture2D:
	return load(ICONS + icon_name + ".svg")


static func star(on: bool) -> Texture2D:
	return load(ICONS + ("star.png" if on else "star_off.png"))


## Apparition : le contrôle grandit avec un dépassement élastique.
static func pop_in(control: Control, delay := 0.0, from := 0.6) -> void:
	control.pivot_offset = control.size / 2.0
	control.scale = Vector2.ONE * from
	control.modulate.a = 0.0
	var tween := control.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(control, "modulate:a", 1.0, 0.12)
	tween.parallel().tween_property(control, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
