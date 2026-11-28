
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection_area: Area2D = $DetectionArea
@onready var wall_ray: RayCast2D = $WallRay
@onready var edge_ray: RayCast2D = $EdgeRay
@onready var edge_ray2: RayCast2D = $EdgeRay2
@onready var spike_spawn: Marker2D = $SpikeSpawn

@export_group("Movement")
@export var move_speed: float = 45.0
@export var turn_cooldown: float = 0.25

@export_group("Attack")
@export var attack_cooldown: float = 2.0

@export_group("Spikes")
@export var spike_scene: PackedScene
@export var spike_count: int = 3
@export var spike_spread: float = 25.0

var player_detected: bool = false
var direction: int = 1
var attacking: bool = false
var can_attack: bool = true
var turn_timer: float = 0.0


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	if turn_timer > 0.0:
		turn_timer -= delta

	check_for_player()

	if not player_detected:
		check_for_obstacles()
		velocity.x = direction * move_speed
	else:
		velocity.x = 0.0

		if can_attack and not attacking:
			attack()

	move_and_slide()

	if is_on_wall() and not player_detected and turn_timer <= 0.0:
		turn_around()

	update_animation()


func check_for_player() -> void:
	player_detected = false

	for body in detection_area.get_overlapping_bodies():
		if body.name == "Jimothee":
			player_detected = true
			break


func check_for_obstacles() -> void:
	if turn_timer > 0.0:
		return

	wall_ray.force_raycast_update()
	edge_ray.force_raycast_update()
	edge_ray2.force_raycast_update()

	var wall_ahead: bool = wall_ray.is_colliding()
	var ground_ahead: bool = (
		edge_ray.is_colliding()
		and edge_ray2.is_colliding()
	)

	if wall_ahead or not ground_ahead:
		turn_around()


func turn_around() -> void:
	direction *= -1
	turn_timer = turn_cooldown


func attack() -> void:
	attacking = true
	can_attack = false

	sprite.play("Attack")
	shoot_spikes()


func shoot_spikes() -> void:
	if spike_scene == null:
		print("ERROR: Spike Scene is not assigned!")
		return

	var target: Node = get_viewport().find_child(
		"Jimothee",
		true,
		false
	)

	if target == null:
		print("ERROR: Jimothee could not be found!")
		return

	var base_direction: Vector2 = (
		target.global_position - spike_spawn.global_position
	).normalized()

	for i in range(spike_count):
		var spike = spike_scene.instantiate()

		var angle_offset: float = deg_to_rad(
			(float(i) - float(spike_count - 1) / 2.0)
			* spike_spread
		)

		var final_direction: Vector2 = base_direction.rotated(
			angle_offset
		)

		get_parent().add_child(spike)

		spike.global_position = spike_spawn.global_position
		spike.direction = final_direction

	print("Hedgehog fired ", spike_count, " spikes!")


func _on_animation_finished() -> void:
	if sprite.animation != "Attack":
		return

	attacking = false
	start_attack_cooldown()


func start_attack_cooldown() -> void:
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func update_animation() -> void:
	if attacking:
		sprite.flip_h = direction < 0
		return

	if player_detected:
		if sprite.animation != "Idle":
			sprite.play("Idle")

	elif absf(velocity.x) > 1.0:
		if sprite.animation != "Walk":
			sprite.play("Walk")

	else:
		if sprite.animation != "Idle":
			sprite.play("Idle")

	sprite.flip_h = direction < 0
