
extends CharacterBody2D

@onready var pivot: Node2D = $Pivot
@onready var ui: Player_UI = $UI

var can_blast = true
var base_power = 700
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var DECEL = 700

var has_blasted = false

func _physics_process(delta: float) -> void:
	var dir_just = Input.is_action_just_pressed("Direction")
	var mag_just = Input.is_action_just_pressed("Magnitude")

	var dir_held = Input.is_action_pressed("Direction")
	var mag_held = Input.is_action_pressed("Magnitude")

	# Reset combo once both keys are released
	if not dir_held and not mag_held:
		has_blasted = false

	# Both keys held: blast
	if dir_held and mag_held:
		print("shouldblast")
		if not has_blasted:
			vector_blast()
			has_blasted = true

	# Only left Shift: direction shift
	
	elif dir_just:
		shift_dir()

	# Only right Shift: magnitude shift
	elif mag_just:
		shift_mag()

	# Deceleration
	velocity = Vector2(
		move_toward(velocity.x, 0, DECEL * delta),
		move_toward(velocity.y, 0, DECEL * delta)
	)

	move_and_slide()


func shift_dir():
	ui.shift_dir()
	pivot.rotation += deg_to_rad(45)


func shift_mag():
	ui.shift_mag()

	if pivot.scale.x < 1.6:
		pivot.scale += Vector2(0.3, 0.3)
	else:
		pivot.scale = Vector2(1, 1)


func vector_blast():
	velocity = Vector2.from_angle(pivot.rotation) * pivot.scale * base_power
