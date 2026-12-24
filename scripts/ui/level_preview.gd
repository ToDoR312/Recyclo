class_name LevelPreview
extends Control
## Plan miniature d'un niveau, dessiné à partir de sa fiche : dalles, obstacles,
## entrées (vert) et sorties (ambre) avec l'image de l'objet.

var level: LevelData


static func make(p_level: LevelData) -> LevelPreview:
	var preview := LevelPreview.new()
	preview.level = p_level
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return preview


func _draw() -> void:
	# Une case de marge de chaque côté, pour les entrées et les sorties.
	var cells := Vector2(level.grid_size) + Vector2(2, 2)
	var tile := minf(size.x / cells.x, size.y / cells.y)
	var origin := (size - cells * tile) / 2.0 + Vector2(tile, tile)
	draw_rect(Rect2(origin, Vector2(level.grid_size) * tile).grow(5.0), UiKit.EDGE)
	for x in level.grid_size.x:
		for y in level.grid_size.y:
			var blocked := Vector2i(x, y) in level.obstacles
			var rect := Rect2(origin + Vector2(x, y) * tile, Vector2(tile, tile)).grow(-1.0)
			draw_rect(rect, Color("8a5a33") if blocked else Color("b9c4bd"))
	for terminal in level.inputs:
		_draw_terminal(terminal, origin, tile, UiKit.GREEN)
	for terminal in level.outputs:
		_draw_terminal(terminal, origin, tile, UiKit.AMBER)


func _draw_terminal(terminal: LevelTerminal, origin: Vector2, tile: float, color: Color) -> void:
	var rect := Rect2(origin + Vector2(terminal.cell) * tile, Vector2(tile, tile))
	draw_rect(rect.grow(-1.0), color)
	var n := terminal.items.size()
	for i in n:       # flux mélangé : les objets sont côte à côte
		var side := tile * (1.0 if n == 1 else 0.62)
		var shift := Vector2((i - (n - 1) / 2.0) * tile * 0.36, 0)
		DrawUtils.draw_item(self, rect.get_center() + shift, terminal.items[i], side)
