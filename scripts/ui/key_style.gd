@tool
class_name KeyStyle
extends StyleBox
## Fond d'un JuicyButton : une tranche sombre et une face claire, superposées.
## Ce sont deux rectangles arrondis distincts (et non un rectangle avec bordure) :
## Godot lisse ainsi correctement les coins du bas.

var side := StyleBoxFlat.new()     ## Tranche, sur toute la hauteur.
var face := StyleBoxFlat.new()     ## Face, qui laisse voir la tranche en bas.
var top := 0.0                     ## Descente de la touche, en pixels.
var bottom := 0.0                  ## Hauteur de tranche visible, en pixels.


static func make(color: Color, depth: int, down: bool) -> KeyStyle:
	var s := KeyStyle.new()
	s.top = depth - 2.0 if down else 0.0
	s.bottom = 2.0 if down else float(depth)
	s.face.bg_color = color
	s.side.bg_color = color.darkened(0.32)
	for part: StyleBoxFlat in [s.side, s.face]:
		part.set_corner_radius_all(20)
		part.corner_detail = 12
		part.anti_aliasing_size = 1.2
	s.side.shadow_color = Color(0.05, 0.12, 0.13, 0.3)
	s.side.shadow_size = 3 if down else 7
	s.side.shadow_offset = Vector2(0, 2 if down else 5)
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 10 + s.top
	s.content_margin_bottom = 10 + s.bottom
	return s


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	rect.position.y += top
	rect.size.y -= top
	side.draw(to_canvas_item, rect)
	face.draw(to_canvas_item, rect.grow_side(SIDE_BOTTOM, -bottom))
