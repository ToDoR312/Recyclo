class_name RecipeItem
extends HBoxContainer
## Un objet d'une recette : « + 2 x [image] » (scenes/ui/components/recipe_item.tscn).


## `plus` : afficher le « + » qui sépare de l'objet précédent.
func setup(item: ItemData, count: int, plus: bool) -> void:
	$Plus.visible = plus
	$Count.visible = count > 1
	$Count.text = "%d x" % count
	$Icon.texture = item.icon
