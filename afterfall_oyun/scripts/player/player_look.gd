extends Node3D
# Fare bakışı: gövdede yaw, kafada pitch + fare kilidi yönetimi.

@export var mouse_sensitivity: float = 0.002
@export var pitch_limit_deg: float = 90.0

var _pitch: float = 0.0


func _ready() -> void:
	# Sahne açılınca fare otomatik kilitlenir
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	# ESC kilidi açar; fare görünürken pencereye tıklamak tekrar kilitler
	if event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_look(event.relative)


func _rotate_look(relative: Vector2) -> void:
	# Yaw: gövdeyi (parent CharacterBody3D) döndür
	var body := get_parent() as Node3D
	if body:
		body.rotate_y(-relative.x * mouse_sensitivity)

	# Pitch: kafayı dikeyde döndür, ±limit ile sınırla
	_pitch = clampf(
		_pitch - relative.y * mouse_sensitivity,
		-deg_to_rad(pitch_limit_deg),
		deg_to_rad(pitch_limit_deg)
	)
	rotation.x = _pitch
