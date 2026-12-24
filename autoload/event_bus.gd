extends Node
## ============================================================================
## EventBus (autoload) : le « tableau d'affichage » des signaux globaux du jeu.
## ============================================================================
## RÔLE
##   Permettre à deux parties du jeu de communiquer SANS se connaître.
##   Exemple : LevelManager émet `delivery_changed`, l'interface l'écoute, mais
##   aucun des deux n'a de référence vers l'autre.
##
## UTILISATION
##   Émettre : EventBus.phase_changed.emit(EventBus.Phase.RUN)
##   Écouter : EventBus.phase_changed.connect(ma_fonction)
## ============================================================================

## Phases d'un niveau.
##   BUILD    : le joueur construit, la simulation est arrêtée.
##   RUN      : la simulation tourne, la construction est verrouillée.
##   COMPLETE : toutes les sorties sont remplies.
enum Phase { BUILD, RUN, COMPLETE }

## Niveau choisi dans le menu. Un autoload survit aux changements de scène :
## c'est ainsi que le menu transmet le niveau à la scène de jeu.
var selected_level: LevelData = null

# Ces signaux sont émis par d'autres scripts : on masque l'avertissement de Godot.
@warning_ignore_start("unused_signal")

## Niveau chargé (LevelManager -> interface, BuildController).
signal level_loaded(level: LevelData)
## Nouvelle phase (LevelManager -> interface, BuildController, bâtiments).
signal phase_changed(phase: int)
## Un compteur de sortie a changé (LevelManager -> GameUI).
signal delivery_changed(output: LevelOutput)
## Niveau réussi : étoiles gagnées, cases occupées (LevelManager -> WinPanel).
signal level_completed(stars: int, cells: int)
## Plus aucun objet ne bouge alors que le niveau n'est pas fini (LevelManager -> GameUI).
signal simulation_stalled
## Bouton Lancer / Arrêter (GameUI -> LevelManager).
signal run_toggle_requested

## Un bâtiment a été posé ou retiré (GridManager -> convoyeurs, LevelManager).
signal building_placed(building: Building)
signal building_removed(building: Building)
## Le nombre de cases occupées par le joueur a changé (GridManager -> GameUI).
signal cells_used_changed(count: int)

## Bâtiment choisi dans la barre ou au clavier (null = main vide).
signal building_selected(data: BuildingData)
## Le joueur a cliqué sur un trieur posé (BuildController -> SorterPopup).
signal sorter_clicked(sorter: Sorter)
## Annuler / rétablir / tout effacer (GameUI -> BuildController).
signal undo_requested
signal redo_requested
signal clear_requested
