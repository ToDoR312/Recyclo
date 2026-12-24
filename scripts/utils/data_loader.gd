class_name DataLoader
extends RefCounted
## Charge toutes les ressources .tres d'un dossier (gère le suffixe .remap des exports).

static func load_all(dir_path: String) -> Array[Resource]:
	var result: Array[Resource] = []
	for file_name in DirAccess.get_files_at(dir_path):
		var clean := file_name.trim_suffix(".remap")
		if clean.ends_with(".tres"):
			result.append(load(dir_path.path_join(clean)))
	return result


## Tous les niveaux, triés par numéro.
static func load_levels() -> Array[LevelData]:
	var levels: Array[LevelData] = []
	for res in load_all("res://data/levels"):
		levels.append(res as LevelData)
	levels.sort_custom(func(a: LevelData, b: LevelData) -> bool: return a.order < b.order)
	return levels
