# Recyclo – briefing du code

Godot 4.7, GDScript, 2D, 1920x1080. Dossier : `C:\Users\rodot\Documents\GodotProjects\recyclo`.
Projet neuf ; la logique (convoyeurs, ports, grille, sauvegarde) reprend celle du prototype `factory-game`, qui n'est pas modifié.
**Version 2** (24/12/2026) : voir la section 10 pour les changements.
Chaque script contient aussi ses propres explications en tête de fichier.

## 1. Le jeu
Un niveau = une grille bornée, des **bennes** (entrées, quantité finie), des **caisses** (sorties, quantité exacte). Le joueur construit, lance, et gagne quand toutes les caisses sont remplies. 20 niveaux, 4 chapitres de 5 ; 4 niveaux réussis ouvrent le chapitre suivant.

| Étoiles | Condition |
|---|---|
| 1 | niveau réussi |
| 2 | cases occupées <= `two_star_cells` |
| 3 | cases occupées <= `three_star_cells` (voir la section 9) |

| Machine | Taille | Recette | Durée |
|---|---|---|---|
| Fonderie | 1x1 | 2 canettes -> 1 aluminium | 1,5 s |
| Broyeur | 1x1 | 1 bouteille -> 1 granulés | 1 s |
| Pulpeur | 1x1 | 1 carton -> 1 papier | 1 s |
| Four verrier | 1x1 | 1 bocal -> 1 verre | 1 s |
| Assembleur de gourdes | 2x2 | aluminium + granulés -> gourde | 2 s |
| Relieuse | 2x2 | 2 papiers + granulés -> cahier | 2 s |
| Assembleur de lampes | 2x2 | verre + cuivre -> lampe | 2 s |
| Atelier de robots | 3x2 | aluminium + cuivre + granulés -> robot | 3 s |
| Démonteur de téléphones | 1x2 | téléphone -> cuivre + granulés | 1,5 s |
| Démonteur d'écrans | 2x2 | écran -> 2 verres + cuivre | 2 s |

Logistique : convoyeur (1,8 case/s, 2 objets par case), séparateur, croisement, trieur.

## 2. Organisation
```
autoload/   event_bus, save_manager, sfx, transition      (chargés en permanence)
scripts/resources/   fiches de données (classes Resource)
scripts/buildings/   building (base) et ses 7 classes filles
scripts/world/       grille, niveau, construction, caméra, effets, décor
scripts/ui/          menus, barre de construction, panneaux
data/       items/ recipes/ buildings/ levels/            (.tres, modifiables dans l'éditeur)
assets/     sprites/ (rendus Blender)  ui/  audio/  fonts/
tools/      scripts Blender et synthèse audio (ignorés par Godot)
```
Scènes : `main_menu` -> `level_select` -> `game`.
```
Game
├── PauseMenu            premier enfant : reçoit Échap en dernier
├── World
│   ├── WorldDecor       sol, mur, obstacles, décor
│   ├── GridManager      les bâtiments sont ses enfants
│   ├── ItemLayer        dessine tous les objets
│   ├── Fx               particules et textes volants
│   ├── Camera
│   ├── LevelManager
│   └── BuildController
└── GameUI               contient BuildBar, SorterPopup, WinPanel, RobotBubble
```
Couches d'affichage (`z_index`) : tapis 0, objets 5, machines 10 + ligne du bas (celles du dessous passent devant), fantôme 50, effets 60.

## 3. Autoloads
**EventBus** – signaux globaux. `selected_level` transmet le niveau choisi au jeu. `enum Phase { BUILD, RUN, COMPLETE }`.

| Signal | Émis par | Écouté par |
|---|---|---|
| `level_loaded(level)` | LevelManager | GameUI, BuildBar, SorterPopup, BuildController |
| `phase_changed(phase)` | LevelManager | interface, BuildController |
| `delivery_changed(output)` | LevelManager | GameUI |
| `level_completed(stars, cells)` | LevelManager | WinPanel |
| `simulation_stalled` | LevelManager | GameUI (robot) |
| `run_toggle_requested` | GameUI, WinPanel | LevelManager |
| `building_placed / building_removed` | GridManager | Conveyor, LevelManager |
| `cells_used_changed(count)` | LevelManager | GameUI |
| `building_selected(data)` | BuildBar, BuildController | BuildController, BuildBar |
| `sorter_clicked(sorter)` | BuildController | SorterPopup |
| `undo / redo / clear_requested` | GameUI | BuildController |

**SaveManager** – `user://save.cfg`. Progression : `get_stars`, `get_best`, `record_result`, `is_chapter_unlocked`, `count_done`, `reset_progress`. Constructions : `get_layout`, `save_layout`. Réglages : `get_setting`, `set_setting`. Touches : `get_key`, `get_key_name`, `set_key`, `reset_keys`. Constante `LEVELS_TO_UNLOCK = 4`.
**Sfx** – `play(nom, hauteur, volume_db)` joue `assets/audio/nom.wav` ; `apply_volumes()`. 16 voix, même son ignoré pendant 35 ms.
**Transition** – `go(chemin_de_scène)` : balayage animé.

## 4. Données (Resource)
| Classe | Attributs | Méthodes |
|---|---|---|
| `ItemData` | `id`, `display_name`, `icon` | |
| `RecipeData` | `input_items`/`input_counts`, `output_items`/`output_counts` (parallèles), `craft_time` | |
| `PortData` | `cell`, `side`, `item` | |
| `BuildingData` | `id`, `display_name`, `description`, `scene`, `size`, `rotatable`, `recipe`, `speed`, `input_ports`, `output_ports`, `sheet`, `frames`, `icon` | `rotation_steps`, `oriented_size`, `oriented_cell`, `oriented_side`, `footprint`, `draw_sheet` |
| `LevelTerminal` | `cell`, `direction`, `items`, `counts`, `rate` | `total` |
| `LevelData` | `order`, `revision`, `chapter`, `display_name`, `tip`, `grid_size`, `obstacles`, `inputs`, `outputs`, `available_buildings`, `three_star_cells`, `two_star_cells` | `stars_for`, `possible_items` |

## 5. Bâtiments
**Building** (base) – attributs `data`, `grid_pos`, `direction`, `grid`, `locked`.
- À redéfinir : `tick(delta)`, `can_accept(item, from_pos)`, `accept(item, from_pos)`, `reset_state()`.
- Commun : `setup`, `push_item(item, from, to)` (tente un transfert), `get_cells`, `get_port_cell`, `get_port_side`.
- Animations : `play_drop` (pose), `play_bump` (rebond), `play_remove`.
- Le nœud est au **centre** de l'empreinte (dans le prototype : centre de la première case).

| Classe | État interne | Règle |
|---|---|---|
| `Conveyor` | `_slots` (`item`, `progress`, `side`), `_turn`, `_frame` | entrée arrière et côtés, sortie avant ; `get_turn_side`, `draw_belt`, `item_offset` |
| `Machine` | `_input_stock`, `_output_stock`, `_crafting`, `_progress` | sans ports : comme un convoyeur ; avec ports : un objet précis par port ; stock d'entrée = 2 cycles |
| `Splitter` | `_item`, `_next` | à tour de rôle ; une sortie bouchée est sautée |
| `Junction` | `_items` par côté | ressort en face |
| `Sorter` | `filter`, `_item` | entrée arrière ; `filter` tout droit, le reste sur les côtés |
| `LevelInput` | `_queue`, `_sent` | flux mélangé entrelacé, toujours dans le même ordre |
| `LevelOutput` | `index`, `item`, `required`, `delivered` | refuse tout autre objet |

## 6. Monde
- **GridManager** – `_cells`, `_buildings`, `bounds`, `running`, `speed`, `belt_phase`, `idle_time`. `step(delta)` avance toute la simulation d'un pas. `can_place`, `place`, `remove`, `redirect` (réoriente un convoyeur), `count_player_cells`, `get_player_layout` / `set_player_layout`, `reset_simulation`, `touch`.
- **LevelManager** – `_load_level`, `toggle_run`, `_on_output_changed` (victoire si toutes les sorties sont remplies), `_complete`. Blocage signalé après `STALL_DELAY` = 2 s simulées sans mouvement.
- **BuildController** – `selected`, `direction`, piles `_undo` / `_redo`. `_trace_to` trace une ligne et oriente les convoyeurs. `set_filter`, `undo`, `redo`, `clear_all`.
- **Fx** – `place_dust`, `remove_puff`, `delivery`. **CameraController** – `fit`, `shake`. **WorldDecor** – `build`. **ItemLayer** – appelle `Conveyor.draw_items`.

## 7. Interface
- **UiKit** : couleurs (`PANEL` fond, `EDGE` liseré, `RECESS` retrait, `SLOT` cases et boutons neutres, `TEXT`, `MUTED`), polices, `theme`, `panel`, `label`, `image`, `pop_in`. Changer une couleur ici la change partout.
- **JuicyButton** : bouton à ressort. `make(texte, couleur, taille, icône)`, `set_color`, `kick(force)`. Réglages du ressort : `STIFFNESS`, `DAMPING`. Son fond est dessiné par **KeyStyle** (tranche + face).
- **GameUI**, **BuildBar**, **BuildingCard**, **SorterPopup**, **RobotBubble**, **WinPanel**, **PauseMenu**, **SettingsPanel**, `main_menu`.
- **level_select** : une page par chapitre. `_go_to(chapitre)` change de page, `_show_page(côté)` la construit et la fait glisser, `_make_card` crée une carte. Navigation : flèches, onglets, touches gauche / droite, molette.
- **LevelPreview** : plan miniature d'un niveau. `make(level)`.

## 8. Ajouter du contenu
- **Niveau** : dupliquer un `.tres` de `data/levels/`, changer `order`. Si tu modifies le plan d'un niveau existant, augmente `revision` : l'ancien score et l'ancienne construction ne s'appliquent plus. Le menu affiche les chapitres 1 à 4 (`CHAPTERS` dans `level_select.gd`).
- **Machine** : une recette, une fiche `BuildingData` (scène `machine.tscn`), une planche d'images.
- **Son** : remplacer le `.wav` du même nom.
- **Modèle 3D** : `tools/blender/recyclo_modeles.blend` contient tous les modèles. Ils sont générés par `items.py` et `machines.py` ; les rendus viennent de `r_items.py`, `r_machines.py`, `r_world.py`, `r_title.py` (Python avec `bpy`, `pillow`, `numpy`, `opencv-python`). Modifier seulement le `.blend` ne change pas les images du jeu.

## 9. Équilibrage
**Difficulté D** : un programme place les machines au hasard et trace les convoyeurs au plus court. D = -log10(part de tentatives réussies) : D = 2 signifie 1 réussite sur 100. Les plans des niveaux 2 à 20 ont été choisis pour que D augmente dans chaque chapitre.

| Chapitre | D des 5 niveaux |
|---|---|
| 1 | 0,2 / 1,6 / 2,6 / 2,8 / 3,2 |
| 2 | 1,9 / 2,8 / 3,5 / 4,1 / 5,8 |
| 3 | 2,9 / 3,6 / 4,1 / 4,3 / 4,6 |
| 4 | 2,8 / 3,8 / 4,5 / 5,0 / plus de 6 |

**Seuil de 3 étoiles** : entre la meilleure solution trouvée et ce qu'atteignent les 15 % de meilleures tentatives au hasard, avec au moins 1 à 3 cases de marge. Chaque niveau a été vérifié avec 8 calculs de solution indépendants, joués avec le vrai code du jeu.

D mesure la recherche d'un tracé, pas la compréhension d'une nouvelle mécanique : c'est une estimation, à corriger avec des retours de joueurs.

## 10. Version 2
- **Flou / pixels** : le filtre de textures du projet était réglé sur « Nearest Mipmap » (3) au lieu de « Linear Mipmap » (2). Réglage : Projet > Rendering > Textures > Canvas Textures > Default Texture Filter. Les polices sont générées au double de leur taille avec des mipmaps (onglet Import) pour rester nettes quand un bouton grossit.
- **Objets centrés** : `Conveyor.BELT_LIFT` remonte les objets de 0,065 case, car le tapis est surélevé et vu de biais.
- **Interface** : fond crème remplacé par un vert sapin.
- **Sélection des niveaux** : une page par chapitre.
- **Niveaux 2 à 20** : nouveaux plans (`revision = 2`), nouveaux seuils. « Rentrée scolaire » passe en 10, « Trois clients » (9) remplace « Un tiers, deux tiers ».
- **Caméra** : `FREE_AREA` cadre la grille entre les panneaux.

## 11. Limites connues
- Le séparateur ne partage à parts égales que si aucune sortie n'est bouchée. Un objet envoyé en trop vers une caisse pleine reste bloqué sur le tapis.
- Un trieur sans filtre laisse tout passer.
