class_name DrawUtils
extends RefCounted
## Aides de dessin communes. À appeler depuis le _draw() d'un nœud.

const FONT: Font = preload("res://assets/fonts/fredoka_600.ttf")


## Objet centré sur `pos`, de côté `size` pixels.
static func draw_item(canvas: CanvasItem, pos: Vector2, item: ItemData, size: float, tint := Color.WHITE) -> void:
	canvas.draw_texture_rect(item.icon, Rect2(pos - Vector2.ONE * size / 2.0, Vector2.ONE * size), false, tint)


## Pastille ronde cerclée contenant l'objet (ports des machines).
static func draw_badge(canvas: CanvasItem, pos: Vector2, item: ItemData, radius: float, ring: Color, alpha := 1.0) -> void:
	canvas.draw_circle(pos + Vector2(0, radius * 0.18), radius * 1.1, Color(0, 0, 0, 0.3 * alpha), true, -1.0, true)
	canvas.draw_circle(pos, radius * 1.08, Color(ring, alpha), true, -1.0, true)
	canvas.draw_circle(pos, radius * 0.86, Color(0.97, 0.95, 0.88, alpha), true, -1.0, true)
	draw_item(canvas, pos, item, radius * 1.65, Color(1, 1, 1, alpha))


## Étiquette « image + texte » des entrées et des sorties.
static func draw_counter(canvas: CanvasItem, pos: Vector2, item: ItemData, text: String, tile: float, done := false) -> void:
	var size := Vector2(tile * 0.86, tile * 0.38)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("4fb95b") if done else Color("fbf4e2")
	box.border_color = Color("1f2a3a")
	box.set_border_width_all(4)
	box.set_corner_radius_all(int(tile * 0.14))
	canvas.draw_style_box(box, Rect2(pos - size / 2.0, size))
	draw_item(canvas, pos + Vector2(-size.x * 0.27, 0), item, tile * 0.34)
	var font_size := int(tile * (0.25 if text.length() < 4 else 0.21))
	var width := size.x * 0.56
	canvas.draw_string(FONT, pos + Vector2(-size.x * 0.06, font_size * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, Color("1f2a3a"))
