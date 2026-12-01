extends CharacterBody3D

@onready var _3d_character: CharacterBody3D = $"."
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var player: PLAYER
@export var GAME : MainGame
@onready var move: Timer = $move

@export var current_location : ParentLocation

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var started = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("Debug"):
		anim_swap()
		
	if GAME.parents_can_move==false:
		move.paused=true
	else:
		move.paused=false
		if started == false:
			move.start()
			started=true
	
	if current_location.name=="ParentLocation9" or current_location.name=="ParentLocation22" or current_location.name=="ParentLocation23":
		var target:Vector3 =player.global_position
		look_at(target)
		rotate_y(deg_to_rad(180))
		if GAME.in_game==true:
			GAME.caught(self)

	move_and_slide()

func anim_swap():
	var random_swap = randi_range(0,10)
	rotation.y=deg_to_rad(randf_range(0,360))
	if random_swap == 0:
		animation_player.play("mixamo_com")
	if random_swap == 1:
		animation_player.play("mixamo_com_001")
	if random_swap == 2:
		animation_player.play("mixamo_com_002")
	if random_swap == 3:
		animation_player.play("mixamo_com_003")
	if random_swap == 4:
		animation_player.play("mixamo_com_004")
	if random_swap == 5:
		animation_player.play("mixamo_com_005")
	if random_swap == 6:
		animation_player.play("mixamo_com_001")
	if random_swap == 7:
		animation_player.play("mixamo_com_002")
	if random_swap == 8:
		animation_player.play("mixamo_com_003")
	if random_swap == 9:
		animation_player.play("mixamo_com_004")
	if random_swap == 10:
		animation_player.play("mixamo_com_005")
		
func move_location ():
	var random_pick = randf()
	if random_pick > 0.3:
		global_position=current_location.right_location.global_position
		current_location=current_location.right_location
	else:
		global_position=current_location.left_location.global_position
		current_location=current_location.left_location

func _on_move_timeout() -> void:
	anim_swap()
	move_location()
	move.wait_time=randf_range(2,9)
	move.start()
