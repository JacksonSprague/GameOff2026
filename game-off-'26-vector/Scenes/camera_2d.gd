
extends Camera2D

@export_group("Camera Follow")
@export var follow_smoothing: float = 8.0

@export_group("Zoom")
@export var default_zoom: float = 2.0
@export var min_zoom: float = 0.7
@export var max_zoom: float = 3.0
@export var zoom_step: float = 0.2
@export var zoom_smoothing: float = 10.0

var target_zoom: float = 2.0


func _ready() -> void:
	make_current()

	# Update the camera in sync with physics.
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS

	# Smooth camera following.
	position_smoothing_enabled = true
	position_smoothing_speed = follow_smoothing

	# Camera boundaries.
	limit_left = -416
	limit_right = 1920
	limit_top = 182
	limit_bottom = 1083

	limit_smoothed = true

	# Starting zoom.
	target_zoom = default_zoom
	zoom = Vector2.ONE * default_zoom


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-zoom_smoothing * delta)

	var new_zoom := lerpf(
		zoom.x,
		target_zoom,
		weight
	)

	zoom = Vector2.ONE * new_zoom


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:

		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			change_zoom(zoom_step)

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			change_zoom(-zoom_step)


func change_zoom(amount: float) -> void:
	target_zoom = clampf(
		target_zoom + amount,
		min_zoom,
		max_zoom
	)
