extends CharacterBody3D
class_name PLAYER

@export_group("Mouse Settings")
@export var mouse_sensitivity: float = 0.005
@export var smooth_speed: float = 15.0

@onready var camera: Camera3D = $Camera3D

var target_rotation_x: float = 0.0
var target_rotation_y: float = PI

var current_rotation_x: float = 0.0
var current_rotation_y: float = PI


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			return

		target_rotation_y -= event.relative.x * mouse_sensitivity
		target_rotation_x -= event.relative.y * mouse_sensitivity

		target_rotation_x = clampf(
			target_rotation_x,
			deg_to_rad(-80),
			deg_to_rad(80)
		)


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-smooth_speed * delta)
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		current_rotation_x = lerpf(
			current_rotation_x,
			target_rotation_x,
			weight
		)

		current_rotation_y = lerpf(
			current_rotation_y,
			target_rotation_y,
			weight
		)

		rotation.y = current_rotation_y
		camera.rotation.x = current_rotation_x


func _physics_process(_delta: float) -> void:
	velocity = Vector3.ZERO
	move_and_slide()
