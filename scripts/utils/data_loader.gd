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


static var _levels: Array[LevelData] = []     # Gardés en mémoire après la première lecture.


## Tous les niveaux, triés par numéro. Les fichiers ne sont lus qu'une fois.
static func load_levels() -> Array[LevelData]:
	if _levels.is_empty():
		for res in load_all("res://data/levels"):
			_levels.append(res as LevelData)
		_levels.sort_custom(func(a: LevelData, b: LevelData) -> bool: return a.order < b.order)
	return _levels
