class_name SettingsPanel
extends PanelContainer
## ============================================================================
## SettingsPanel : réglages (affichage, son) et touches. Utilisé par le menu
## principal et par la pause. Chaque changement est appliqué et enregistré aussitôt.
## ============================================================================
## SCÈNE : scenes/ui/settings_panel.tscn. Chaque ligne est une petite scène :
##   SettingSlider (volume), SettingSwitch (oui / non), LanguageRow (langue), KeyRow (touche).
## CHANGER UNE TOUCHE : clic sur la touche affichée, puis appui sur la nouvelle.
## ============================================================================

signal closed

var _waiting: KeyRow = null            # Ligne en attente d'une touche (null = aucune).


func _ready() -> void:
	for row: KeyRow in %Keys.get_children():
		row.change_requested.connect(_wait_for)
	_wait_for(null)


# Changement de langue : les noms de touches (Espace / Space) sont à refaire.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_wait_for(null)


# _input passe AVANT les boutons et le jeu : la touche capturée n'a aucun autre effet.
func _input(event: InputEvent) -> void:
	if _waiting == null or not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		SaveManager.set_key(_waiting.action, event.keycode)
		Sfx.play("select")
		_wait_for(null)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_wait_for(null)


# Met `row` en attente et rafraîchit toutes les lignes (deux touches ont pu être échangées).
func _wait_for(row: KeyRow) -> void:
	_waiting = row
	for other: KeyRow in %Keys.get_children():
		other.refresh(other == row)


func _on_back_pressed() -> void:
	_wait_for(null)
	closed.emit()


func _on_defaults_pressed() -> void:
	SaveManager.reset_keys()
	_wait_for(null)
