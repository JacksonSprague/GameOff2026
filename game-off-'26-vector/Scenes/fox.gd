
extends CharacterBody2D

@export_group("Movement")
@export var patrol_speed: float = 45.0
@export var chase_speed: float = 100.0
@export var gravity: float = 980.0

@export_group("Detection")
@export var chase_distance: float = 100.0
@export var attack_distance: float = 45.0
@export var attack_height_tolerance: float = 24.0

@export_group("Attack")
@export var damage: int = 1
@export var attack_animation_duration: float = 0.6
@export var attack_sleep_duration: float = 10.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var detection_area: Area2D = $DetectionArea

@onready var wall_ray: RayCast2D = $WallRay
@onready var edge_ray: RayCast2D = $EdgeRay
@onready var edge_ray2: RayCast2D = $EdgeRay2

var direction: int = 1
var player: CharacterBody2D = null

var player_in_detection: bool = false
var chasing: bool = false
var attacking: bool = false
var sleeping: bool = true
var sleeping_after_attack: bool = false

var look_timer: float = 0.0
var look_duration: float = 0.8


func _ready() -> void:
	detection_area.body_entered.connect(_on_detection_area_body_entered)
	detection_area.body_exited.connect(_on_detection_area_body_exited)

	wall_ray.enabled = true
	edge_ray.enabled = true
	edge_ray2.enabled = true

	set_sleeping(true)
	play_animation("Sleep")


func _physics_process(delta: float) -> void:
	if sleeping:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	check_player_distance()
	update_behavior()

	move_and_slide()


func set_sleeping(value: bool) -> void:
	sleeping = value

	body_collision.set_deferred("disabled", value)

	if value:
		velocity.x = 0.0
		velocity.y = 0.0
		chasing = false
		play_animation("Sleep")


func check_player_distance() -> void:
	if not is_instance_valid(player):
		player = null
		player_in_detection = false
		chasing = false
		return

	var distance := global_position.distance_to(
		player.global_position
	)

	chasing = distance <= chase_distance


func update_behavior() -> void:
	if sleeping_after_attack:
		velocity.x = 0.0
		return

	if not player_in_detection or not is_instance_valid(player):
		set_sleeping(true)
		return

	if not chasing:
		velocity.x = direction * patrol_speed

		look_timer += get_physics_process_delta_time()

		if look_timer < look_duration:
			play_animation("Look")
		else:
			play_animation("Walk")

		check_patrol_rays()
		return

	chase_player()


func chase_player() -> void:
	if not is_instance_valid(player):
		return

	var horizontal_distance := absf(
		player.global_position.x - global_position.x
	)

	var vertical_distance := absf(
		player.global_position.y - global_position.y
	)

	var difference := player.global_position.x - global_position.x

	direction = 1 if difference > 0 else -1
	update_facing()

	if horizontal_distance <= attack_distance and vertical_distance <= attack_height_tolerance:
		start_attack()
		return

	velocity.x = direction * chase_speed
	play_animation("Walk")


func start_attack() -> void:
	if attacking or sleeping_after_attack:
		return

	attacking = true
	velocity.x = 0.0

	play_animation("Attack")
	damage_player()

	await get_tree().create_timer(
		attack_animation_duration
	).timeout

	if not is_inside_tree():
		return

	sleeping_after_attack = true
	attacking = false

	set_sleeping(true)

	await get_tree().create_timer(
		attack_sleep_duration
	).timeout

	if not is_inside_tree():
		return

	sleeping_after_attack = false

	if player_in_detection and is_instance_valid(player):
		set_sleeping(false)
		look_timer = 0.0
		play_animation("Look")


func check_patrol_rays() -> void:
	wall_ray.force_raycast_update()
	edge_ray.force_raycast_update()
	edge_ray2.force_raycast_update()

	if wall_ray.is_colliding():
		turn_around()
		return

	if direction == 1 and not edge_ray.is_colliding():
		turn_around()
		return

	if direction == -1 and not edge_ray2.is_colliding():
		turn_around()
		return


func turn_around() -> void:
	direction *= -1
	update_facing()


func update_facing() -> void:
	sprite.flip_h = direction < 0

	wall_ray.position.x = absf(wall_ray.position.x) * direction
	edge_ray.position.x = absf(edge_ray.position.x) * direction
	edge_ray2.position.x = absf(edge_ray2.position.x) * direction


func damage_player() -> void:
	if not is_instance_valid(player):
		return

	var health = player.get_node_or_null("Health")

	if health != null and health.has_method("take_damage"):
		health.take_damage(damage)


func play_animation(animation_name: String) -> void:
	if sprite.animation != animation_name:
		sprite.play(animation_name)


func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.name != "Jimothee":
		return

	player = body as CharacterBody2D
	player_in_detection = true

	if not sleeping_after_attack:
		set_sleeping(false)
		look_timer = 0.0
		play_animation("Look")


func _on_detection_area_body_exited(body: Node2D) -> void:
	if body != player:
		return

	player = null
	player_in_detection = false
	chasing = false
	look_timer = 0.0

	if not sleeping_after_attack and not attacking:
		set_sleeping(true)
