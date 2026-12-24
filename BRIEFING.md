# Recyclo – briefing du code

Godot 4.7, GDScript, 2D, 1920x1080. Dossier : `C:\Users\rodot\Documents\GodotProjects\recyclo`.
Projet neuf ; la logique (convoyeurs, ports, grille, sauvegarde) reprend celle du prototype `factory-game`, qui n'est pas modifié.
**Version 4** (24/12/2026) : voir la section 10 pour les changements.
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
autoload/   event_bus, save_manager (scripts)  sfx, transition (scènes)   chargés en permanence
scenes/     main_menu, level_select, game      les 3 écrans
  ui/             game_ui, pause_menu, settings_panel, win_panel, build_bar, building_card,
                  sorter_popup, robot_bubble, chapter_page
  ui/components/  éléments répétés : level_card, goal_row, build_button, item_button,
                  recipe_item, setting_slider, setting_switch, key_row
  buildings/      une scène par classe de bâtiment, et counter (étiquette « image + nombre »)
  effects/        dust, puff, sparks, steam, ring, floating_text
  world/          prop (obstacle ou décor)
scripts/    resources/ (fiches de données)  buildings/  world/  ui/  utils/
data/       items/ recipes/ buildings/ levels/            (.tres, modifiables dans l'éditeur)
assets/     sprites/ (rendus Blender)  ui/ (dont recyclo_theme.tres)  audio/  fonts/
tools/      scripts Blender et synthèse audio (ignorés par Godot)
```
Écrans : `main_menu` -> `level_select` -> `game`.
```
Game
├── PauseMenu  (scène)   premier enfant : reçoit Échap en dernier
├── World
│   ├── WorldDecor       dalles ; enfants Ground (sol), Wall (mur), Props (obstacles, décor)
│   ├── GridManager      les bâtiments posés deviennent ses enfants
│   ├── ItemLayer        dessine tous les objets en transit
│   ├── Fx               crée les effets
│   ├── Camera
│   ├── LevelManager
│   └── BuildController
└── GameUI     (scène)   GoalPanel, Corner, Tools, RunColumn, BuildBar, Help, RobotBubble, SorterPopup, WinPanel
```

### Ce qui est dans les scènes, ce qui est créé en jeu
- **Dans les scènes** : tous les écrans, panneaux, boutons, textes, images, particules, lecteurs audio. Les boutons sont reliés à leurs fonctions `_on_..._pressed` par l'onglet **Signaux** de l'éditeur.
- **Créé en jeu, à partir d'une scène** : ce dont le nombre dépend des données, soit les bâtiments, `LevelCard`, `GoalRow`, `BuildButton`, `ItemButton`, `RecipeItem`, `Prop` et les effets.
- **Dessiné par code** (`_draw`) : dalles du sol, objets en transit, pastilles des ports, fantôme de pose, plan miniature d'un niveau.
- **Les 20 niveaux** restent des fiches `data/levels/*.tres`, et non des scènes : on les modifie dans l'inspecteur.
- Un nœud écrit `%Nom` dans un script est un **nom unique** (symbole % dans l'arborescence) : tu peux le déplacer dans la scène, pas le renommer. Un nœud écrit `$A/B` ne doit être ni déplacé ni renommé sans corriger le script.
- Un panneau masqué (`PauseMenu`, `WinPanel`, `SorterPopup`, `RobotBubble`) s'ouvre par sa propre scène, où il est visible.

Couches d'affichage (`z_index`) : tapis 0 à 8 (selon la ligne), objets 9, machines 10 + ligne du bas (celles du dessous passent devant), fantôme 50, effets 60.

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
**Sfx** (`autoload/sfx.tscn`) – `play(nom, hauteur, volume_db)` joue `assets/audio/nom.wav` ; `apply_volumes()`. Nœuds : `Music` et 16 lecteurs dans `Voices` ; bus « Musique » et « Effets » dans `default_bus_layout.tres`, même son ignoré pendant 35 ms.
**Transition** (`autoload/transition.tscn`) – `go(chemin_de_scène)` : balayage animé par `assets/ui/transition.gdshader`.

## 4. Données (Resource)
| Classe | Attributs | Méthodes |
|---|---|---|
| `ItemData` | `id`, `display_name`, `icon` | |
| `RecipeData` | `input_items`/`input_counts`, `output_items`/`output_counts` (parallèles), `craft_time` | |
| `PortData` | `cell`, `side`, `item` | |
| `BuildingData` | `id`, `display_name`, `description`, `scene`, `size`, `rotatable`, `recipe`, `speed`, `input_ports`, `output_ports`, `sheet` (image fixe), `anim_path`, `anim_frames`, `anim_columns`, `anim_tops`, `anim_areas`, `anim_time` (pièces mobiles), `icon` | `rotation_steps`, `oriented_size`, `oriented_cell`, `oriented_side`, `footprint`, `sheet_region`, `anim_region`, `anim_area`, `draw_sheet` (fantôme), `request_anim`, `get_anim_sheet`, `release_anim` |
| `LevelTerminal` | `cell`, `direction`, `items`, `counts`, `rate` | `total` |
| `LevelData` | `order`, `revision`, `chapter`, `display_name`, `tip`, `grid_size`, `obstacles`, `inputs`, `outputs`, `available_buildings`, `three_star_cells`, `two_star_cells` | `stars_for`, `possible_items` |

## 5. Bâtiments
**Building** (base) – attributs `data`, `grid_pos`, `direction`, `grid`, `locked`.
- À redéfinir : `tick(delta)`, `can_accept(item, from_pos)`, `accept(item, from_pos)`, `reset_state()`.
- Commun : `setup`, `push_item(item, from, to)` (tente un transfert), `get_cells`, `get_port_cell`, `get_port_side`.
- Animations : `play_drop` (pose), `play_bump` (rebond), `play_remove` ; `advance_anim(delta, active)` fait tourner les pièces mobiles, avec départ et arrêt progressifs (`ANIM_RAMP`). Attributs : `_anim` (position dans la boucle), `_anim_speed`.
- Nœuds de chaque scène : `Body` (image fixe, `_show_body`) et `MovingPart` (pièces mobiles, `_show_moving_part`). L'image visible dans l'éditeur est un exemple : en jeu, elle vient de la fiche du bâtiment. Une classe fille qui définit `_ready` appelle `super()`.
- Le nœud est au **centre** de l'empreinte (dans le prototype : centre de la première case).

| Classe | État interne | Règle |
|---|---|---|
| `Conveyor` | `_slots` (`item`, `progress`, `side`), `_turn`, `_frame` | entrée arrière et côtés, sortie avant ; `get_turn_side`, `belt_region`, `draw_belt` (fantôme), `item_offset` |
| `Machine` | `_input_stock`, `_output_stock`, `_crafting`, `_progress` | sans ports : comme un convoyeur ; avec ports : un objet précis par port ; stock d'entrée = 2 cycles. Nœuds `Ports` (`PortBadges`) et `Progress` (barre, `_show_progress`) |
| `Splitter` | `_item`, `_next` | à tour de rôle ; une sortie bouchée est sautée |
| `Junction` | `_items` par côté | ressort en face |
| `Sorter` | `filter`, `_item` | entrée arrière ; `filter` tout droit, le reste sur les côtés. Nœud `FilterIcon` |
| `LevelInput` | `_queue`, `_sent` | flux mélangé entrelacé, toujours dans le même ordre. Un `Counter` par type d'objet |
| `LevelOutput` | `index`, `item`, `required`, `delivered` | refuse tout autre objet. Nœud `Counter` |
| `Counter` (étiquette, pas un bâtiment) | `done_style` | `set_item(item)`, `set_text(texte, rempli)` |

## 6. Monde
- **GridManager** – `_cells`, `_buildings`, `bounds`, `running`, `speed`, `belt_phase`, `idle_time`. `step(delta)` avance toute la simulation d'un pas. `can_place`, `place`, `remove`, `redirect` (réoriente un convoyeur), `count_player_cells`, `get_player_layout` / `set_player_layout`, `reset_simulation`, `touch`.
- **LevelManager** – `_load_level`, `toggle_run`, `_on_output_changed` (victoire si toutes les sorties sont remplies), `_complete`. Blocage signalé après `STALL_DELAY` = 2 s simulées sans mouvement.
- **BuildController** – `selected`, `direction`, piles `_undo` / `_redo`. `_trace_to` trace une ligne et oriente les convoyeurs. `set_filter`, `undo`, `redo`, `clear_all`.
- **Fx** – `place_dust`, `remove_puff`, `delivery` ; `_burst(scène, position)` crée un effet. **CameraController** – `fit`, `shake`. **WorldDecor** – `build`. **ItemLayer** – appelle `Conveyor.draw_items`.

## 7. Interface
- **recyclo_theme.tres** : polices, panneaux, curseurs, marges. Un double-clic ouvre l'éditeur de thème. Variantes à choisir dans l'inspecteur (**Theme Type Variation**) : `LabelStrong` (gras), `LabelMuted` (secondaire), `PanelSmall`, `PanelCard`, `PanelBar`, `PanelLarge`, `PanelRecess`.
- **UiKit** : couleurs appliquées par les scripts pendant le jeu, `icon`, `star`, `pop_in` (apparition élastique). Pour changer la couleur de fond partout, modifier `UiKit.PANEL` **et** le thème.
- **JuicyButton** : bouton à ressort. Dans l'inspecteur : `base_color`, `click_sound` (vide = muet), `tilt`. Méthodes : `set_color`, `kick(force)`, `_size_pitch` (hauteur du son selon la taille). Son fond est dessiné par **KeyStyle** (tranche + face). Le script est en `@tool` : l'aspect final est visible dans l'éditeur.

| Classe | Rôle | Méthodes principales |
|---|---|---|
| `main_menu` | écran titre | `_show_settings` |
| `level_select` | une page par chapitre | `_go_to(chapitre)`, `_show_page(côté)`, `_lock_tab` |
| `LevelCard` (hérite de `JuicyButton`) | carte d'un niveau | `setup(level, unlocked, color)` |
| `LevelPreview` | plan miniature | attribut `level` |
| `GameUI` | interface d'un niveau | `_on_level_loaded`, `_on_phase_changed`, `_paint_speeds` |
| `GoalRow` | un objectif | `setup(terminal)`, `set_progress(output)` |
| `BuildBar` | barre de construction | `_show_card`, attribut `slide_y` |
| `BuildingCard`, `RecipeItem` | fiche au survol, objet d'une recette | `setup(...)` |
| `SorterPopup` | choix du filtre | `open(sorter)` |
| `RobotBubble` | conseils | `say(message)`, `hide_bubble` |
| `WinPanel` | réussite | `_show_result`, `_fill_panel`, `_land_star` |
| `PauseMenu` | pause | `open`, `close` |
| `SettingsPanel` | réglages | `_wait_for(row)` : attend une touche |
| `SettingSlider`, `SettingSwitch` | une ligne de réglage | attributs `caption`, `setting` |
| `KeyRow` | une touche | attributs `caption`, `action` ; `refresh(waiting)` ; signal `change_requested` |

## 8. Ajouter du contenu
- **Niveau** : dupliquer un `.tres` de `data/levels/`, changer `order`. Si tu modifies le plan d'un niveau existant, augmente `revision` : l'ancien score et l'ancienne construction ne s'appliquent plus. Le menu affiche les chapitres 1 à 4 (`CHAPTERS` dans `level_select.gd`).
- **Machine** : une recette, une fiche `BuildingData` (scène `machine.tscn`), une image fixe et une planche animée (`r_machines.py` ; zone mobile à déclarer dans `ANIM`, dans `machines.py`).
- **Réglage** : dupliquer un `SettingSwitch` dans `settings_panel.tscn`, puis ajouter son nom à `DEFAULT_SETTINGS` (`save_manager.gd`).
- **Effet visuel** : modifier la scène dans `scenes/effects/` (cocher `Emitting` pour le voir).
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

## 10. Historique
### Version 4
- **Scènes** : l'interface, les bâtiments, le décor, les effets, le son et la transition étaient construits par code. Ils sont maintenant dans 37 scènes, visibles et modifiables dans l'éditeur. Les règles, les niveaux et la sauvegarde n'ont pas changé.
- **Son de survol** : le fichier de la version 3.2 était environ 10 dB trop faible sur des haut-parleurs de portable. Il est refait, plus présent.

### Version 3.2
- **Sons des boutons** : `hover`, `click`, `select`, `undo`, `cancel` et `popup` refaits, plus graves et feutrés. La hauteur dépend de la taille du bouton (`JuicyButton._size_pitch`). `click_sound = ""` rend muet un bouton dont l'action a déjà un son (Lancer, annuler, rétablir, effacer).

### Version 3.1
- **Flou sur les machines** : le fondu entre deux images de la version 3 montrait les pièces en double. Il est supprimé. Chaque boucle compte 64 images nettes, jouées à raison d'une par rafraîchissement à 60 Hz (`anim_time` = 64 / 60 s).
- **Mémoire** : `LevelManager` charge en arrière-plan les seules planches d'animation du niveau et les libère à la sortie.

### Version 3
- **Raccord des convoyeurs** : droit et virage sont construits par la même fonction (`belt` dans `machines.py`), avec le même éclairage. Chaque image déborde de sa case (`Conveyor.ART_SIZE`), et les lignes du bas passent devant celles du haut. `Conveyor.arc_point` donne aux objets la même vitesse qu'aux chevrons dans les virages.
- **Objets** : les 15 sont refaits dans le style des machines, sans contour noir, avec une ombre douce. Les granulés sont dans un bac, l'aluminium est en gros lingots.
- **Animations des machines** : image fixe et zone mobile séparées, départ et arrêt progressifs. Durée d'une boucle : `anim_time` dans la fiche du bâtiment.

### Version 2
- **Flou / pixels** : le filtre de textures du projet était réglé sur « Nearest Mipmap » (3) au lieu de « Linear Mipmap » (2). Réglage : Projet > Rendering > Textures > Canvas Textures > Default Texture Filter. Les polices sont générées au double de leur taille avec des mipmaps (onglet Import) pour rester nettes quand un bouton grossit.
- **Objets centrés** : `Conveyor.BELT_LIFT` remonte les objets de 0,065 case, car le tapis est surélevé et vu de biais.
- **Interface** : fond crème remplacé par un vert sapin.
- **Sélection des niveaux** : une page par chapitre.
- **Niveaux 2 à 20** : nouveaux plans (`revision = 2`), nouveaux seuils. « Rentrée scolaire » passe en 10, « Trois clients » (9) remplace « Un tiers, deux tiers ».
- **Caméra** : `FREE_AREA` cadre la grille entre les panneaux.

## 11. Limites connues
- Le séparateur ne partage à parts égales que si aucune sortie n'est bouchée. Un objet envoyé en trop vers une caisse pleine reste bloqué sur le tapis.
- Un trieur sans filtre laisse tout passer.
