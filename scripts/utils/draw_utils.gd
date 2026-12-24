class_name DrawUtils
extends RefCounted
## Aides de dessin communes. À appeler depuis le _draw() d'un nœud.

## Objet centré sur `pos`, de côté `size` pixels.
static func draw_item(canvas: CanvasItem, pos: Vector2, item: ItemData, size: float, tint := Color.WHITE) -> void:
	canvas.draw_texture_rect(item.icon, Rect2(pos - Vector2.ONE * size / 2.0, Vector2.ONE * size), false, tint)


## Pastille ronde cerclée contenant l'objet (ports des machines).
static func draw_badge(canvas: CanvasItem, pos: Vector2, item: ItemData, radius: float, ring: Color, alpha := 1.0) -> void:
	canvas.draw_circle(pos + Vector2(0, radius * 0.18), radius * 1.1, Color(0, 0, 0, 0.3 * alpha), true, -1.0, true)
	canvas.draw_circle(pos, radius * 1.08, Color(ring, alpha), true, -1.0, true)
	canvas.draw_circle(pos, radius * 0.86, Color(UiKit.SLOT, alpha), true, -1.0, true)
	draw_item(canvas, pos, item, radius * 1.65, Color(1, 1, 1, alpha))
