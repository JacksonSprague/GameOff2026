extends CharacterBody3D
@onready var _3d_character: CharacterBody3D = $"."
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var player: PLAYER
@export var cam_1: Camera3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("Debug"):
		anim_swap()
		
	print(is_visible_to_camera(cam_1))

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

func is_visible_to_camera(camera: Camera3D) -> bool:
	# Is the enemy within the camera's view?
	if not camera.is_position_in_frustum(global_position):
		return false

	# Is something blocking the camera's view?
	var space_state = get_world_3d().direct_space_state

	var query = PhysicsRayQueryParameters3D.create(
		camera.global_position,
		global_position
	)

	query.exclude = [self]

	var result = space_state.intersect_ray(query)

	# No obstacle between camera and enemy
	return result.is_empty()

func _on_visible_on_screen_notifier_3d_screen_entered() -> void:
	print("visible")


func _on_visible_on_screen_notifier_3d_screen_exited() -> void:
	print("invisible")
