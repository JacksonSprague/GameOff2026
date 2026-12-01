
extends Node3D
class_name MainGame

var in_game: bool = false
@export var player_ref: PLAYER
@onready var click: AudioStreamPlayer3D = $Click

@onready var jumpscare_2: AudioStreamPlayer3D = $JUMPSCARE2

@export_group("Screen Transition")
@export var slide_duration: float = 0.4
@onready var jumpscare: AudioStreamPlayer3D = $JUMPSCARE

@export_group("Game Camera Zoom")
@export var game_zoom_step: float = 0.2
@onready var game_music: AudioStreamPlayer3D = $Game_Music
@onready var cam_music: AudioStreamPlayer3D = $Cam_Music
@onready var cam_static_long: AudioStreamPlayer3D = $Cam_Static_long
@onready var cam_swap: AudioStreamPlayer3D = $Cam_Swap

@onready var screen: MeshInstance3D = $Screen

@onready var game_viewport: SubViewport = $CameraMonitor/GameViewport
@onready var security_viewport: SubViewport = $CameraMonitor/SecurityViewport
@onready var feed_camera: Camera3D = $CameraMonitor/SecurityViewport/Camera3D

@onready var cheat_sound: AudioStreamPlayer = $CheatSound

@onready var camera_ui: Control = $CameraMonitor/SecurityViewport/CameraUI
@onready var static_transition: VideoStreamPlayer = $CameraMonitor/SecurityViewport/CameraUI/StaticTransition

@onready var camera1: TextureButton = $CameraMonitor/SecurityViewport/CameraUI/Camera1
@onready var camera2: TextureButton = $CameraMonitor/SecurityViewport/CameraUI/Camera2

@onready var security_cameras: Array[Camera3D] = [
	$SecurityCameras/LivingRoomCamera,
	$SecurityCameras/KitchenCamera,
	$SecurityCameras/HallwayCamera,
	$SecurityCameras/DiningRoomCamera
]

var camera_indicators: Array[Label] = []

var current_camera_index: int = 0
var monitor_open: bool = false
var game_started: bool = false
var transitioning: bool = false

var screen_material: ShaderMaterial
var current_screen_texture: Texture2D

var cheat_sequence: Array[Key] = [
	KEY_UP,
	KEY_UP,
	KEY_DOWN,
	KEY_DOWN,
	KEY_LEFT,
	KEY_RIGHT,
	KEY_LEFT,
	KEY_RIGHT
]

var cheat_progress: int = 0
var secret_character_unlocked: bool = false


func _ready() -> void:
	game_viewport.size = Vector2i(1920, 1080)
	security_viewport.size = Vector2i(1920, 1080)

	game_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	security_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	security_viewport.world_3d = get_viewport().world_3d

	cam_music.playing = true
	game_music.playing = true
	cam_static_long.playing = true

	var timer = Timer.new()
	timer.wait_time = 0.1
	timer.one_shot = true
	add_child(timer)
	timer.start()
	await timer.timeout

	cam_music.stream_paused = true
	game_music.stream_paused = true
	cam_static_long.stream_paused = true

	var transition_shader := load("res://monitor_transition.gdshader") as Shader

	if transition_shader == null:
		push_error("Could not load monitor_transition.gdshader!")
		return

	screen_material = ShaderMaterial.new()
	screen_material.shader = transition_shader

	screen.set_surface_override_material(0, screen_material)

	current_screen_texture = game_viewport.get_texture()

	screen_material.set_shader_parameter("old_screen", current_screen_texture)
	screen_material.set_shader_parameter("new_screen", current_screen_texture)
	screen_material.set_shader_parameter("progress", 1.0)
	screen_material.set_shader_parameter("direction", 1.0)

	camera1.pressed.connect(func(): switch_camera(0))
	camera2.pressed.connect(func(): switch_camera(1))

	create_camera_indicator_ui()

	camera_ui.visible = false

	static_transition.visible = false
	static_transition.expand = true
	static_transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	static_transition.z_index = 100

	static_transition.finished.connect(_on_static_finished)

	update_feed_camera()
	update_camera_indicators()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED



func create_camera_indicator_ui() -> void:
	var panel := PanelContainer.new()
	panel.name = "CameraIndicatorPanel"
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -400
	panel.offset_right = 400
	panel.offset_top = 25
	panel.offset_bottom = 90

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.02, 0.02, 0.02, 0.85)
	panel_style.border_color = Color(0.4, 0.4, 0.4, 0.8)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", panel_style)

	camera_ui.add_child(panel)

	var container := HBoxContainer.new()
	container.alignment = BoxContainer.ALIGNMENT_CENTER
	container.add_theme_constant_override("separation", 25)
	panel.add_child(container)

	var camera_names := [
		"LIVING ROOM",
		"KITCHEN",
		"HALLWAY",
		"DINING ROOM"
	]

	for camera_name in camera_names:
		var indicator := Label.new()
		indicator.text = "● " + camera_name
		indicator.add_theme_font_size_override("font_size", 20)
		indicator.add_theme_color_override("font_color", Color.GRAY)
		indicator.add_theme_color_override("font_shadow_color", Color.BLACK)
		indicator.add_theme_constant_override("shadow_offset_x", 2)
		indicator.add_theme_constant_override("shadow_offset_y", 2)

		container.add_child(indicator)
		camera_indicators.append(indicator)



func _input(event: InputEvent) -> void:
	if transitioning:
		return

	if not game_started and not monitor_open:
		check_cheat_code(event)

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			click.play()

			if monitor_open:
				close_monitor()
				in_game = true
				game_music.stream_paused = false
				cam_static_long.stream_paused = true
				cam_music.stream_paused = true
			else:
				open_monitor()
				in_game = false
				game_music.stream_paused = true
				cam_static_long.stream_paused = false
				cam_music.stream_paused = false

			get_viewport().set_input_as_handled()
			return

		if event.keycode == KEY_SPACE and monitor_open:
			click.play()
			cam_swap.play()
			scroll_camera(1)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton and event.pressed:
		if not monitor_open and game_started:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				forward_game_zoom(game_zoom_step)
				get_viewport().set_input_as_handled()
				return

			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				forward_game_zoom(-game_zoom_step)
				get_viewport().set_input_as_handled()
				return

	if event.is_action_pressed("ui_accept"):
		click.play()

		if not game_started:
			var main_menu = game_viewport.get_node_or_null("MainMenu2D")

			if main_menu != null:
				game_music.stream_paused = false
				game_started = true
				in_game = true
				main_menu._on_enter_pressed()

			get_viewport().set_input_as_handled()


func check_cheat_code(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if secret_character_unlocked:
		return

	var key: Key = event.keycode

	if key not in cheat_sequence:
		return

	if key == cheat_sequence[cheat_progress]:
		cheat_progress += 1
	else:
		cheat_progress = 0

		if key == cheat_sequence[0]:
			cheat_progress = 1

	if cheat_progress >= cheat_sequence.size():
		secret_character_unlocked = true

		var main_menu = game_viewport.get_node_or_null("MainMenu2D")

		if main_menu != null:
			main_menu.unlock_secret_character()

		show_cheat_notification()
		cheat_sound.play()

		print("SECRET CHARACTER UNLOCKED!")


func show_cheat_notification() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "CheatNotification"
	canvas.layer = 100

	game_viewport.add_child(canvas)

	var label := Label.new()
	label.text = "CHEATCODE ACTIVATED!"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	label.add_theme_font_size_override("font_size", 42)
	label.add_theme_color_override("font_color", Color.YELLOW)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 4)
	label.add_theme_constant_override("shadow_offset_y", 4)

	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.position = Vector2(-300, -40)
	label.size = Vector2(600, 80)

	canvas.add_child(label)

	await get_tree().create_timer(3.0).timeout

	if is_instance_valid(canvas):
		canvas.queue_free()


func forward_game_zoom(amount: float) -> void:
	var game_camera = game_viewport.find_child("Camera2D", true, false)

	if game_camera == null:
		push_warning("Could not find Camera2D inside GameViewport!")
		return

	if game_camera.has_method("change_zoom"):
		game_camera.change_zoom(amount)
	else:
		push_warning("Camera2D is missing the change_zoom() function!")


func update_camera_indicators() -> void:
	for i in range(camera_indicators.size()):
		if i == current_camera_index:
			camera_indicators[i].add_theme_color_override("font_color", Color.YELLOW)
		else:
			camera_indicators[i].add_theme_color_override("font_color", Color.GRAY)


func scroll_camera(direction: int) -> void:
	var next_index = current_camera_index + direction

	if next_index >= security_cameras.size():
		next_index = 0
	elif next_index < 0:
		next_index = security_cameras.size() - 1

	switch_camera(next_index)


func open_monitor() -> void:
	if transitioning:
		return

	monitor_open = true
	camera_ui.visible = true

	update_feed_camera()
	update_camera_indicators()

	await slide_to(
		security_viewport.get_texture(),
		1.0
	)


func close_monitor() -> void:
	if transitioning:
		return

	monitor_open = false

	static_transition.stop()
	static_transition.visible = false

	await slide_to(
		game_viewport.get_texture(),
		-1.0
	)

	camera_ui.visible = false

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
		in_game = true
		static_transition.visible = true
		static_transition.stop()
		static_transition.play()


func slide_to(new_texture: Texture2D, direction: float) -> void:
	if transitioning:
		return

	transitioning = true

	screen_material.set_shader_parameter("old_screen", current_screen_texture)
	screen_material.set_shader_parameter("new_screen", new_texture)
	screen_material.set_shader_parameter("direction", direction)
	screen_material.set_shader_parameter("progress", 0.0)

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_method(
		func(value: float):
			screen_material.set_shader_parameter("progress", value),
		0.0,
		1.0,
		slide_duration
	)

	await tween.finished

	current_screen_texture = new_texture

	screen_material.set_shader_parameter("old_screen", current_screen_texture)
	screen_material.set_shader_parameter("new_screen", current_screen_texture)
	screen_material.set_shader_parameter("progress", 1.0)

	transitioning = false


func _on_static_finished() -> void:
	static_transition.visible = false
	in_game = false


func caught(parent_ref: CharacterBody3D) -> void:
	in_game = false
	cam_music.playing = false
	game_music.playing = false
	cam_static_long.playing = false

	jumpscare.play()
	jumpscare_2.play()

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var camera = player_ref.camera

	var target_position = parent_ref.global_position
	target_position.y += 2.0

	var start_rotation = camera.global_basis.get_rotation_quaternion()
	var target_rotation = camera.global_transform.looking_at(target_position, Vector3.UP).basis.get_rotation_quaternion()

	var tween = create_tween()

	tween.tween_method(
		func(progress: float):
			camera.global_basis = Basis(start_rotation.slerp(target_rotation, progress)),
		0.0,
		1.0,
		0.3
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
