
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection_area: Area2D = $DetectionArea
@onready var wall_ray: RayCast2D = $WallRay
@onready var edge_ray: RayCast2D = $EdgeRay
@onready var spike_spawn: Marker2D = $SpikeSpawn

@export_group("Movement")
@export var move_speed: float = 45.0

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


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(_delta: float) -> void:
	check_for_player()
	check_for_obstacles()

	if player_detected:
		velocity.x = 0

		if can_attack and not attacking:
			attack()
	else:
		velocity.x = direction * move_speed

	move_and_slide()
	update_animation()


func check_for_player() -> void:
	player_detected = false

	for body in detection_area.get_overlapping_bodies():
		if body.name == "Jimothee":
			player_detected = true
			break


func check_for_obstacles() -> void:
	wall_ray.target_position.x = 25 * direction
	edge_ray.position.x = 12 * direction

	wall_ray.force_raycast_update()
	edge_ray.force_raycast_update()

	if wall_ray.is_colliding() or not edge_ray.is_colliding():
		direction *= -1
		update_ray_positions()


func update_ray_positions() -> void:
	wall_ray.target_position.x = 25 * direction
	edge_ray.position.x = 12 * direction


func attack() -> void:
	attacking = true
	can_attack = false

	sprite.play("Attack")
	shoot_spikes()


func shoot_spikes() -> void:
	if spike_scene == null:
		print("ERROR: Spike Scene is not assigned!")
		return

	var target = get_tree().current_scene.find_child("Jimothee", true, false)

	if target == null:
		print("ERROR: Jimothee could not be found!")
		return

	var base_direction = (
		target.global_position - spike_spawn.global_position
	).normalized()

	for i in range(spike_count):
		var spike = spike_scene.instantiate()

		var angle_offset = deg_to_rad(
			(float(i) - float(spike_count - 1) / 2.0) * spike_spread
		)

		var final_direction = base_direction.rotated(angle_offset)

		get_tree().current_scene.add_child(spike)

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
