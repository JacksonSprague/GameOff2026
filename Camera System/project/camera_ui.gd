extends Control

@onready var static_transition: VideoStreamPlayer = $StaticTransition
@onready var static_sound: AudioStreamPlayer = $StaticSound

@export var transition_time: float = 1.5

var switching: bool = false


func _ready() -> void:
	static_transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	static_transition.position = Vector2.ZERO
	static_transition.size = get_viewport_rect().size
	static_transition.expand = true
	static_transition.z_index = 100
	static_transition.mouse_filter = Control.MOUSE_FILTER_IGNORE
	static_transition.hide()

	$Camera1.pressed.connect(_on_camera_1_pressed)
	$Camera2.pressed.connect(_on_camera_2_pressed)


func _on_camera_1_pressed() -> void:
	switch_camera("res://Camera01.tscn")


func _on_camera_2_pressed() -> void:
	switch_camera("res://Camera02.tscn")


func switch_camera(scene_path: String) -> void:
	if switching:
		return

	switching = true

	static_transition.show()
	static_transition.stop()
	static_transition.play()

	static_sound.stop()
	static_sound.play()

	await get_tree().create_timer(transition_time).timeout

	get_tree().change_scene_to_file(scene_path)
