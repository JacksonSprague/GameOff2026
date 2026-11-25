
extends CharacterBody2D

@onready var camera: Camera2D = $Camera2D

@export_group("Movement")
@export var move_speed: float = 240.0
@export var acceleration: float = 1200.0
@export var deceleration: float = 1500.0
@export var air_control: float = 0.75

@export_group("Jump")
@export var jump_force: float = 420.0
@export var jump_cut_multiplier: float = 0.5
@export var fall_gravity_multiplier: float = 1.4

@export_group("Leap Charge")
@export var charge_time: float = 1.5
@export var minimum_leap_horizontal: float = 300.0
@export var maximum_leap_horizontal: float = 650.0
@export var minimum_leap_vertical: float = 100.0
@export var maximum_leap_vertical: float = 260.0

@export_group("Camera Shake")
@export var maximum_shake: float = 7.0
@export var shake_intensity: float = 1.0

var is_charging: bool = false
var is_leaping: bool = false
var current_charge: float = 0.0

var facing_direction: float = 1.0
var leap_direction: float = 1.0

var camera_base_offset: Vector2


func _ready() -> void:
	camera_base_offset = camera.offset


func _physics_process(delta: float) -> void:
	handle_leap_charge(delta)
	handle_movement(delta)
	handle_jump()
	apply_gravity(delta)
	move_and_slide()
	update_camera_shake()

	if is_on_floor() and velocity.y >= 0.0:
		is_leaping = false


func handle_movement(delta: float) -> void:
	var direction: float = Input.get_axis("Left2D", "Right2D")

	var control: float = 1.0

	if not is_on_floor():
		control = air_control

	if is_charging:
		velocity.x = move_toward(
			velocity.x,
			0.0,
			deceleration * delta
		)
		return

	if direction != 0.0:
		facing_direction = sign(direction)

		velocity.x = move_toward(
			velocity.x,
			direction * move_speed,
			acceleration * control * delta
		)

	elif not is_leaping:
		velocity.x = move_toward(
			velocity.x,
			0.0,
			deceleration * control * delta
		)


func handle_jump() -> void:
	if is_charging or is_leaping:
		return

	if Input.is_action_just_pressed("Jump2D") and is_on_floor():
		velocity.y = -jump_force

	if Input.is_action_just_released("Jump2D") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier


func handle_leap_charge(delta: float) -> void:
	if Input.is_action_just_pressed("Leap2D") and is_on_floor() and not is_leaping:
		is_charging = true
		current_charge = 0.0

		var direction: float = Input.get_axis("Left2D", "Right2D")

		if direction != 0.0:
			leap_direction = sign(direction)
		else:
			leap_direction = facing_direction

	if is_charging:
		if not is_on_floor():
			is_charging = false
			current_charge = 0.0
			return

		if Input.is_action_pressed("Leap2D"):
			current_charge = minf(
				current_charge + delta,
				charge_time
			)

		if Input.is_action_just_released("Leap2D"):
			release_leap()


func release_leap() -> void:
	var charge_percent: float = current_charge / charge_time

	var horizontal_force: float = lerpf(
		minimum_leap_horizontal,
		maximum_leap_horizontal,
		charge_percent
	)

	var vertical_force: float = lerpf(
		minimum_leap_vertical,
		maximum_leap_vertical,
		charge_percent
	)

	velocity.x = leap_direction * horizontal_force
	velocity.y = -vertical_force

	is_charging = false
	is_leaping = true
	current_charge = 0.0


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		var gravity_multiplier: float = 1.0

		if velocity.y > 0.0:
			gravity_multiplier = fall_gravity_multiplier

		velocity += get_gravity() * gravity_multiplier * delta


func update_camera_shake() -> void:
	if is_charging:
		var charge_percent: float = current_charge / charge_time
		var shake_amount: float = maximum_shake * charge_percent * shake_intensity

		camera.offset = camera_base_offset + Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
	else:
		camera.offset = camera_base_offset
