
extends Node3D

@export var normal_indicator_scale := Vector2(1.0, 1.0)
@export var selected_indicator_scale := Vector2(1.4, 1.4)

@onready var screen: MeshInstance3D = $Screen

@onready var game_viewport: SubViewport = $CameraMonitor/GameViewport
@onready var security_viewport: SubViewport = $CameraMonitor/SecurityViewport
@onready var feed_camera: Camera3D = $CameraMonitor/SecurityViewport/Camera3D

@onready var camera_ui: Control = $CameraMonitor/SecurityViewport/CameraUI
@onready var static_transition: VideoStreamPlayer = $CameraMonitor/SecurityViewport/CameraUI/StaticTransition

@onready var living_room_indicator: AnimatedSprite2D = $CameraMonitor/SecurityViewport/CameraUI/LivingRoomIndicator
@onready var kitchen_indicator: AnimatedSprite2D = $CameraMonitor/SecurityViewport/CameraUI/KitchenIndicator
@onready var hallway_indicator: AnimatedSprite2D = $CameraMonitor/SecurityViewport/CameraUI/HallwayIndicator

@onready var camera1: TextureButton = $CameraMonitor/SecurityViewport/CameraUI/Camera1
@onready var camera2: TextureButton = $CameraMonitor/SecurityViewport/CameraUI/Camera2

@onready var security_cameras: Array[Camera3D] = [
	$SecurityCameras/LivingRoomCamera,
	$SecurityCameras/KitchenCamera,
	$SecurityCameras/HallwayCamera
]

var camera_indicators: Array[AnimatedSprite2D] = []

var current_camera_index := 0
var monitor_open := false

var screen_material: StandardMaterial3D





func _ready() -> void:
	game_viewport.size = Vector2i(1920, 1080)
	security_viewport.size = Vector2i(1920, 1080)

	game_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	security_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	security_viewport.world_3d = get_viewport().world_3d

	screen_material = StandardMaterial3D.new()
	screen_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	camera1.pressed.connect(func(): switch_camera(0))
	camera2.pressed.connect(func(): switch_camera(1))

	camera_indicators = [
		living_room_indicator,
		kitchen_indicator,
		hallway_indicator
	]

	for indicator in camera_indicators:
		indicator.play("default")

	camera_ui.visible = false
	static_transition.visible = false
	static_transition.expand = true
	static_transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	static_transition.z_index = 100

	static_transition.finished.connect(_on_static_finished)

	update_feed_camera()
	update_camera_indicators()
	show_2d_game()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED




func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.keycode == KEY_TAB and event.pressed and not event.echo:
			if monitor_open:
				close_monitor()
			else:
				open_monitor()

			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton and event.pressed and monitor_open:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_camera(-1)
			get_viewport().set_input_as_handled()

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_camera(1)
			get_viewport().set_input_as_handled()
	

	if event.is_action_pressed("ui_accept"):
		$CameraMonitor/GameViewport/MainMenu2D._on_enter_pressed()


func update_camera_indicators() -> void:
	for i in range(camera_indicators.size()):
		if i == current_camera_index:
			camera_indicators[i].scale = selected_indicator_scale
		else:
			camera_indicators[i].scale = normal_indicator_scale


func scroll_camera(direction: int) -> void:
	var next_index = current_camera_index + direction

	if next_index >= security_cameras.size():
		next_index = 0
	elif next_index < 0:
		next_index = security_cameras.size() - 1

	switch_camera(next_index)


func open_monitor() -> void:
	monitor_open = true
	camera_ui.visible = true

	update_feed_camera()
	update_camera_indicators()
	show_security_camera()

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_monitor() -> void:
	monitor_open = false
	camera_ui.visible = false

	static_transition.stop()
	static_transition.visible = false

	show_2d_game()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func update_feed_camera() -> void:
	var selected_camera: Camera3D = security_cameras[current_camera_index]

	feed_camera.global_transform = selected_camera.global_transform
	feed_camera.fov = selected_camera.fov
	feed_camera.projection = selected_camera.projection
	feed_camera.size = selected_camera.size


func switch_camera(index: int) -> void:
	if index < 0 or index >= security_cameras.size():
		return

	if index == current_camera_index:
		return

	current_camera_index = index

	update_camera_indicators()
	update_feed_camera()

	if monitor_open:
		static_transition.visible = true
		static_transition.stop()
		static_transition.play()


func _on_static_finished() -> void:
	static_transition.visible = false


func show_2d_game() -> void:
	screen_material.albedo_texture = game_viewport.get_texture()
	screen.set_surface_override_material(0, screen_material)


func show_security_camera() -> void:
	update_feed_camera()
	feed_camera.make_current()

	screen_material.albedo_texture = security_viewport.get_texture()
	screen.set_surface_override_material(0, screen_material)
