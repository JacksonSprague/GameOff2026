extends CharacterBody2D


const SPEED = 800.0
const JUMP_VELOCITY = -1880
const GRAV_MULT = 4


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta * GRAV_MULT

	# Handle jump.
	if Input.is_action_just_pressed("Jump2D") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Left2D", "Right2D")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
