
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_ray: RayCast2D = $WallRay
@onready var ground_ray: RayCast2D = $GroundRay

@export_group("Movement")
@export var walk_speed: float = 45.0
@export var patrol_direction: float = 1.0

@export_group("Attack")
@export var attack_speed: float = 130.0
@export var detection_range: float = 120.0
@export var attack_duration: float = 0.8

var player: CharacterBody2D
var direction: float = 1.0
var is_attacking: bool = false
var attack_timer: float = 0.0


func _ready() -> void:
	direction = signf(patrol_direction)

	if direction == 0.0:
		direction = 1.0

	wall_ray.enabled = true
	ground_ray.enabled = true

	player = get_tree().get_first_node_in_group("player") as CharacterBody2D

	if player == null:
		print("HEDGEHOG: Could not find player group!")
	else:
		print("HEDGEHOG: Found Jimothee!")

	update_facing()
	sprite.play("Walk")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D

	if not is_on_floor():
		velocity += get_gravity() * delta

	if player != null and not is_attacking:
		var distance: float = global_position.distance_to(player.global_position)

		if distance <= detection_range:
			print("HEDGEHOG: Player detected!")
			start_attack()

	if is_attacking:
		handle_attack(delta)
	else:
		handle_patrol()

	move_and_slide()


func handle_patrol() -> void:
	wall_ray.force_raycast_update()
	ground_ray.force_raycast_update()

	if wall_ray.is_colliding():
		print("HEDGEHOG: Wall detected!")
		direction *= -1.0
		update_facing()
	elif not ground_ray.is_colliding():
		print("HEDGEHOG: Edge detected!")
		direction *= -1.0
		update_facing()

	velocity.x = direction * walk_speed

	if sprite.animation != "Walk":
		sprite.play("Walk")


func start_attack() -> void:
	if not is_instance_valid(player):
		return

	is_attacking = true
	attack_timer = attack_duration

	direction = signf(player.global_position.x - global_position.x)

	if direction == 0.0:
		direction = 1.0

	update_facing()
	sprite.play("Attack")

	print("HEDGEHOG: Attack animation started!")


func handle_attack(delta: float) -> void:
	attack_timer -= delta
	velocity.x = direction * attack_speed

	if attack_timer <= 0.0:
		is_attacking = false
		velocity.x = 0.0
		sprite.play("Idle")


func update_facing() -> void:
	sprite.flip_h = direction < 0.0
	wall_ray.target_position = Vector2(18.0 * direction, 0.0)
	ground_ray.position.x = 12.0 * direction
