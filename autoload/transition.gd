extends CanvasLayer
## Transition (autoload) : changement de scène masqué par un balayage de chevrons,
## le motif des convoyeurs. Usage : Transition.go("res://scenes/game.tscn").

const CODE := "
shader_type canvas_item;
uniform float progress = 0.0;              // 0 = rien, 1 = écran couvert, 2 = sorti
void fragment() {
	float edge = UV.x - 0.18 * (0.5 - abs(UV.y - 0.5)) * 2.0;   // bord en pointe
	float front = progress * 1.4 - 0.2;
	float back = (progress - 1.0) * 1.4 - 0.2;
	float inside = step(edge, front) * step(back, edge);
	float stripe = step(front - 0.07, edge) + step(edge, back + 0.07) * step(1.0, progress);
	vec3 col = mix(vec3(0.106, 0.29, 0.27), vec3(0.96, 0.65, 0.14), clamp(stripe, 0.0, 1.0));
	COLOR = vec4(col, inside);
}"

var _rect := ColorRect.new()
var _busy := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = CODE
	var material := ShaderMaterial.new()
	material.shader = shader
	_rect.material = material
	_rect.visible = false
	add_child(_rect)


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
