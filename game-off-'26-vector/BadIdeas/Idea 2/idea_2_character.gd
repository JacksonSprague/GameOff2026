
extends CharacterBody2D

const SPEED = 700.0
const JUMP_VELOCITY = -110000.0

@export var gravity_strength: float = 800.0

var gravity_direction: Vector2 = Vector2.DOWN


func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity += gravity_direction * gravity_strength * delta

	# Get movement direction
	var direction := Input.get_axis("ui_left", "ui_right")

	# Calculate movement relative to gravity
	var right_direction := Vector2(
		gravity_direction.y,
		-gravity_direction.x
	)

	if direction:
		velocity += right_direction * direction * SPEED * delta
	else:
		var horizontal_velocity = velocity.dot(right_direction)
		velocity -= right_direction * horizontal_velocity

	# Shift gravity
	if Input.is_action_just_pressed("Interact"):
		shift_gravity()

	# Update floor direction
	up_direction = -gravity_direction

	move_and_slide()


func shift_gravity() -> void:
	gravity_direction = Vector2(
		-gravity_direction.y,
		gravity_direction.x
	)

	velocity = Vector2.ZERO
