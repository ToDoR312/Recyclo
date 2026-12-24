extends CanvasLayer
## Transition (autoload) : changement de scène masqué par un balayage de chevrons,
## le motif des convoyeurs. Scène : autoload/transition.tscn ; dessin du balayage :
## assets/ui/transition.gdshader. Usage : Transition.go("res://scenes/game.tscn").

var _busy := false

@onready var _rect: ColorRect = $Sweep


func go(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	_rect.visible = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP     # aucun clic pendant le balayage
	Sfx.play("whoosh")
	var tween := create_tween()
	tween.tween_method(_set_progress, 0.0, 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file(scene_path))
	tween.tween_interval(0.12)
	tween.tween_method(_set_progress, 1.0, 2.0, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_rect.visible = false
		_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_busy = false)


func _set_progress(value: float) -> void:
	(_rect.material as ShaderMaterial).set_shader_parameter("progress", value)
