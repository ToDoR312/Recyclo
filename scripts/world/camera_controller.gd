class_name CameraController
extends Camera2D
## Caméra : cadrage du niveau, déplacement au clavier ou au clic molette, zoom à la
## molette vers la souris, secousse lors des poses.

const ZOOM_MIN := 0.35
const ZOOM_MAX := 1.8
const PAN_SPEED := 1100.0

var _target_zoom := 1.0
var _target_pos := Vector2.ZERO
var _shake := 0.0


## Centre la grille dans la zone libre entre les panneaux de l'interface.
func fit(grid_size: Vector2i) -> void:
	var tile := float(GridManager.TILE_SIZE)
	var view := get_viewport_rect().size
	_target_zoom = clampf(minf(view.x / ((grid_size.x + 6.0) * tile), view.y / ((grid_size.y + 3.6) * tile)), ZOOM_MIN, 1.15)
	# Décalage vers le bas : la barre de construction occupe le bas de l'écran.
	_target_pos = Vector2(grid_size) * tile / 2.0 + Vector2(0, 0.55 * tile)
	position = _target_pos
	zoom = Vector2.ONE * _target_zoom * 0.8      # léger zoom avant à l'ouverture


func shake(amount: float) -> void:
	if SaveManager.get_setting("shake"):
		_shake = maxf(_shake, amount)


func _process(delta: float) -> void:
	var move := Vector2(Input.get_axis(&"camera_left", &"camera_right"), Input.get_axis(&"camera_up", &"camera_down"))
	_target_pos += move * PAN_SPEED * delta / zoom.x
	# Lissage exponentiel : même rendu quelle que soit la fréquence d'image.
	var weight := 1.0 - exp(-14.0 * delta)
	position = position.lerp(_target_pos, weight)
	zoom = zoom.lerp(Vector2.ONE * _target_zoom, weight)
	_shake = move_toward(_shake, 0.0, delta * 45.0)
	offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at_mouse(1.12)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at_mouse(1.0 / 1.12)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		_target_pos -= event.relative / zoom.x


# Garde le point sous la souris immobile pendant le zoom.
func _zoom_at_mouse(factor: float) -> void:
	var old := _target_zoom
	_target_zoom = clampf(_target_zoom * factor, ZOOM_MIN, ZOOM_MAX)
	var from_center := get_viewport().get_mouse_position() - get_viewport_rect().size / 2.0
	_target_pos += from_center / old - from_center / _target_zoom
