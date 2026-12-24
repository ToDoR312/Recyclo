class_name BuildingCard
extends PanelContainer
## Fiche d'un bâtiment : nom, description, recette illustrée, durée et taille.
## Affichée au survol des boutons de construction et à la découverte d'une machine.

var data: BuildingData


static func make(p_data: BuildingData) -> BuildingCard:
	var card := BuildingCard.new()
	card.data = p_data
	return card


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.box(UiKit.PANEL, 24, 22))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := UiKit.vbox(10)
	add_child(column)
	column.add_child(UiKit.label(data.display_name, 32, UiKit.TEXT, true))
	var text := UiKit.label(data.description, 22, UiKit.MUTED)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 420
	column.add_child(text)
	if data.recipe != null:
		column.add_child(make_recipe(data.recipe, 64))
		column.add_child(UiKit.label("%s s par cycle  ·  %d x %d cases" % [String.num(data.recipe.craft_time, 1), data.size.x, data.size.y], 20, UiKit.MUTED))


## Ligne « 2 [papier] + 1 [granulés]  ->  1 [cahier] ».
static func make_recipe(recipe: RecipeData, icon_size: float) -> Control:
	var frame := UiKit.panel(UiKit.RECESS, 16, 12)
	(frame.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := UiKit.hbox(8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	frame.add_child(row)
	_add_items(row, recipe.input_items, recipe.input_counts, icon_size)
	row.add_child(UiKit.image(UiKit.icon("arrow"), icon_size * 0.6))
	_add_items(row, recipe.output_items, recipe.output_counts, icon_size)
	return frame


static func _add_items(row: HBoxContainer, items: Array[ItemData], counts: Array[int], icon_size: float) -> void:
	for i in items.size():
		if i > 0:
			row.add_child(UiKit.label("+", int(icon_size * 0.5), UiKit.TEXT, true))
		if counts[i] > 1:
			row.add_child(UiKit.label("%d x" % counts[i], int(icon_size * 0.42), UiKit.TEXT, true))
		var picture := UiKit.image(items[i].icon, icon_size)
		row.add_child(picture)
