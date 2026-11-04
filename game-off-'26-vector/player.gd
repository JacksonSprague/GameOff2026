extends CharacterBody2D
@onready var pivot: Node2D = $Pivot


var can_blast = true
var base_power = 700

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var DECEL = 700


@onready var ui: Player_UI = $UI



func _physics_process(delta: float) -> void:

	if Input.is_action_just_pressed("Direction"):
		if not Input.is_action_pressed("Magnitude"):
			shift_dir()
	if Input.is_action_just_pressed("Magnitude"):
		if not Input.is_action_pressed("Direction"):
			shift_mag()
	if Input.is_action_pressed("TempVector"):
		vector_blast()

	#deceleration
	velocity=Vector2(move_toward(velocity.x,0,DECEL*delta),move_toward(velocity.y,0,DECEL*delta))


	move_and_slide()



func shift_dir():
	ui.shift_dir()
	pivot.rotation+=deg_to_rad(45)


func shift_mag():
	ui.shift_mag()
	if pivot.scale<Vector2(1.6,1.6):
		pivot.scale+=Vector2(0.3,0.3)
	else:
		pivot.scale=Vector2(1,1)
		
		

func vector_blast():
	velocity=Vector2.from_angle(pivot.rotation)*pivot.scale*base_power
	
