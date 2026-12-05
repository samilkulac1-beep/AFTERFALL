extends CharacterBody3D
# Yürüme, koşma, zıplama ve yerçekimi — gövde hareketi tek sorumluluk.

@export var walk_speed: float = 5.0
@export var sprint_speed_multiplier: float = 1.6
@export var jump_velocity: float = 4.5

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _physics_process(delta: float) -> void:
	# Yerçekimi (yerdeyken uygulanmaz)
	if not is_on_floor():
		velocity.y -= _gravity * delta

	# Zıplama
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Yatay hareket girdisi: bakış yönüne göre yerel eksene çevir
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	# Koşma çarpanı
	var speed := walk_speed
	if Input.is_action_pressed("sprint"):
		speed *= sprint_speed_multiplier

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed)

	move_and_slide()
