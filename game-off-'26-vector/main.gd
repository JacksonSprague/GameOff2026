
extends Node3D

@onready var screen: MeshInstance3D = $Screen

@onready var game_viewport: SubViewport = $CameraMonitor/GameViewport
@onready var security_viewport: SubViewport = $CameraMonitor/SecurityViewport

@onready var feed_camera: Camera3D = $CameraMonitor/SecurityViewport/Camera3D

@onready var camera_ui: Control = $CameraMonitor/SecurityViewport/CameraUI

@onready var camera1: TextureButton = $CameraMonitor/SecurityViewport/CameraUI/Camera1
@onready var camera2: TextureButton = $CameraMonitor/SecurityViewport/CameraUI/Camera2

@onready var security_cameras: Array[Camera3D] = [
	$SecurityCameras/LivingRoomCamera,
	$SecurityCameras/KitchenCamera,
	$SecurityCameras/HallwayCamera
]

var current_camera_index: int = 0
var monitor_open: bool = false

var screen_material: StandardMaterial3D

var monitor_area: Area3D
var monitor_collision: CollisionShape3D


func _ready() -> void:

	# Set viewport resolutions.
	game_viewport.size = Vector2i(1920, 1080)
	security_viewport.size = Vector2i(1920, 1080)

	game_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	security_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	# Keep the security viewport in the same 3D world.
	security_viewport.world_3d = get_viewport().world_3d

	# Prevent the security camera from seeing the monitor itself.
	# The player camera can still see it.
	screen.layers = 2
	feed_camera.cull_mask = 1

	var player_camera = get_viewport().get_camera_3d()

	if player_camera != null:
		player_camera.cull_mask |= 2

	# Create the monitor material.
	screen_material = StandardMaterial3D.new()
	screen_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Connect camera buttons.
	camera1.pressed.connect(_on_camera1_pressed)
	camera2.pressed.connect(_on_camera2_pressed)

	# Create the invisible monitor click area.
	create_monitor_area()

	camera_ui.visible = false

	update_feed_camera()
	show_2d_game()

	# Start with the mouse captured.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_key_input(event: InputEvent) -> void:

	if event is InputEventKey:
		if event.keycode == KEY_TAB and event.pressed and not event.echo:

			if monitor_open:
				close_monitor()
			else:
				open_monitor()

			get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:

	if not monitor_open:
		return

	# Forward mouse movement and clicks to the monitor.
	if event is InputEventMouseMotion:
		forward_mouse_motion(event)
		get_viewport().set_input_as_handled()

	elif event is InputEventMouseButton:
		forward_mouse_button(event)
		get_viewport().set_input_as_handled()


# --------------------------------------------------
# MONITOR AREA
# --------------------------------------------------

func create_monitor_area() -> void:

	monitor_area = Area3D.new()
	monitor_area.name = "MonitorArea"

	monitor_area.collision_layer = 2
	monitor_area.collision_mask = 0

	screen.add_child(monitor_area)

	monitor_collision = CollisionShape3D.new()
	monitor_collision.name = "MonitorCollision"

	var shape = BoxShape3D.new()

	# Assumes the Screen uses a standard 2x2 PlaneMesh.
	shape.size = Vector3(2.0, 2.0, 0.08)

	monitor_collision.shape = shape
	monitor_area.add_child(monitor_collision)

	monitor_collision.position = Vector3(0, 0, 0)


# --------------------------------------------------
# MOUSE INPUT
# --------------------------------------------------

func get_monitor_coordinates(mouse_position: Vector2) -> Variant:

	var player_camera = get_viewport().get_camera_3d()

	if player_camera == null:
		return null

	var ray_origin = player_camera.project_ray_origin(mouse_position)
	var ray_direction = player_camera.project_ray_normal(mouse_position)

	var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_direction * 1000.0
	)

	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.collision_mask = 2

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	if result.is_empty():
		return null

	if result.collider != monitor_area:
		return null

	# Convert the hit position into the Screen's local coordinates.
	var local_hit: Vector3 = screen.to_local(result.position)

	# Get the actual mesh boundaries.
	var bounds: AABB = screen.mesh.get_aabb()

	var u = (local_hit.x - bounds.position.x) / bounds.size.x
	var v = 1.0 - ((local_hit.y - bounds.position.y) / bounds.size.y)

	# Ignore clicks outside the screen.
	if u < 0.0 or u > 1.0 or v < 0.0 or v > 1.0:
		return null

	# Convert UV coordinates into viewport pixels.
	return Vector2(
		u * security_viewport.size.x,
		v * security_viewport.size.y
	)


func forward_mouse_motion(original_event: InputEventMouseMotion) -> void:

	var monitor_position = get_monitor_coordinates(original_event.position)

	if monitor_position == null:
		return

	var forwarded_event = InputEventMouseMotion.new()

	forwarded_event.position = monitor_position
	forwarded_event.global_position = monitor_position
	forwarded_event.relative = Vector2.ZERO

	security_viewport.push_input(forwarded_event, true)


func forward_mouse_button(original_event: InputEventMouseButton) -> void:

	var monitor_position = get_monitor_coordinates(original_event.position)

	if monitor_position == null:
		return

	var forwarded_event = InputEventMouseButton.new()

	forwarded_event.button_index = original_event.button_index
	forwarded_event.pressed = original_event.pressed
	forwarded_event.double_click = original_event.double_click

	forwarded_event.position = monitor_position
	forwarded_event.global_position = monitor_position

	security_viewport.push_input(forwarded_event, true)


# --------------------------------------------------
# OPEN AND CLOSE MONITOR
# --------------------------------------------------

func open_monitor() -> void:

	monitor_open = true

	camera_ui.visible = true

	update_feed_camera()
	show_security_camera()

	# Unlock the mouse for monitor interaction.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	print("Security monitor opened")
	print("Mouse mode: ", Input.mouse_mode)


func close_monitor() -> void:

	monitor_open = false

	camera_ui.visible = false

	show_2d_game()

	# Recapture mouse for normal gameplay.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	print("Security monitor closed")


# --------------------------------------------------
# SECURITY CAMERAS
# --------------------------------------------------

func update_feed_camera() -> void:

	if current_camera_index < 0:
		return

	if current_camera_index >= security_cameras.size():
		return

	var selected_camera = security_cameras[current_camera_index]

	feed_camera.global_transform = selected_camera.global_transform

	feed_camera.fov = selected_camera.fov
	feed_camera.projection = selected_camera.projection
	feed_camera.size = selected_camera.size


func switch_camera(index: int) -> void:

	if index < 0 or index >= security_cameras.size():
		return

	current_camera_index = index

	update_feed_camera()

	print("Switched to camera: ", index)


func _on_camera1_pressed() -> void:
	switch_camera(0)


func _on_camera2_pressed() -> void:
	switch_camera(1)


# --------------------------------------------------
# SCREEN TEXTURES
# --------------------------------------------------

func show_2d_game() -> void:

	screen_material.albedo_texture = game_viewport.get_texture()

	screen.set_surface_override_material(0, screen_material)


func show_security_camera() -> void:

	update_feed_camera()

	feed_camera.make_current()

	screen_material.albedo_texture = security_viewport.get_texture()

	screen.set_surface_override_material(0, screen_material)
