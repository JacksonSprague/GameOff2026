
extends Camera2D

@export_group("Camera Toggles")
@export var camera_follow_enabled: bool = true
@export var zoom_enabled: bool = true
@export var camera_clamping_enabled: bool = true

@export_group("Camera Follow")
@export var follow_smoothing: float = 8.0

@export_group("Zoom")
@export var default_zoom: float = 2.0
@export var min_zoom: float = 0.7
@export var max_zoom: float = 3.0
@export var zoom_step: float = 0.2
@export var zoom_smoothing: float = 10.0

@export_group("Camera Clamping")
@export var camera_limit_left: int = -416
@export var camera_limit_right: int = 1920
@export var camera_limit_top: int = 182
@export var camera_limit_bottom: int = 1083

var target_zoom: float = 2.0


func _ready() -> void:
	make_current()

	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS

	position_smoothing_enabled = camera_follow_enabled
	position_smoothing_speed = follow_smoothing

	limit_left = camera_limit_left
	limit_right = camera_limit_right
	limit_top = camera_limit_top
	limit_bottom = camera_limit_bottom

	limit_smoothed = true
	limit_enabled = camera_clamping_enabled

	target_zoom = default_zoom
	zoom = Vector2.ONE * default_zoom


func _process(delta: float) -> void:
	if not zoom_enabled:
		return

	var weight: float = 1.0 - exp(-zoom_smoothing * delta)

	var new_zoom: float = lerpf(
		zoom.x,
		target_zoom,
		weight
	)

	zoom = Vector2.ONE * new_zoom


func _input(event: InputEvent) -> void:
	if not zoom_enabled:
		return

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
