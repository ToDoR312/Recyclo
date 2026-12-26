class_name BuildingCard
extends PanelContainer
## Fiche d'un bâtiment (scenes/ui/building_card.tscn) : nom, description, recette
## illustrée, durée et taille. Affichée par BuildBar au survol d'un bouton.

const RECIPE_ITEM: PackedScene = preload("res://scenes/ui/components/recipe_item.tscn")


## Appelée par BuildBar, après l'ajout à la scène.
func setup(data: BuildingData) -> void:
	$Column/Title.text = data.display_name
	$Column/Description.text = data.description
	var recipe := data.recipe
	$Column/Recipe.visible = recipe != null
	$Column/Info.visible = recipe != null
	if recipe == null:
		return
	$Column/Info.text = tr("%s s par cycle  ·  %d x %d cases") % [String.num(recipe.craft_time, 1), data.size.x, data.size.y]
	_add_items($Column/Recipe/Row/Inputs, recipe.input_items, recipe.input_counts)
	_add_items($Column/Recipe/Row/Outputs, recipe.output_items, recipe.output_counts)


# Un RecipeItem par objet : « 2 x [papier] + [granulés] ».
func _add_items(row: HBoxContainer, items: Array[ItemData], counts: Array[int]) -> void:
	for i in items.size():
		var entry: RecipeItem = RECIPE_ITEM.instantiate()
		row.add_child(entry)
		entry.setup(items[i], counts[i], i > 0)
