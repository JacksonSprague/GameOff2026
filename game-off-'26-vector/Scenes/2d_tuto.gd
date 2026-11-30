
extends Node2D

@export_group("Level")
@export_file("*.tscn") var next_level_path: String = "res://Scenes/level_1.tscn"

@export_group("Tutorial")
@export var complete_font_size: int = 32
@export var restart_font_size: int = 18
@export var pixel_font: Font

@onready var spawn_point: Marker2D = $pawnPoint

var tutorial_complete := false
var loading_level := false
var player: CharacterBody2D
var completion_ui: CanvasLayer


func _ready() -> void:
	add_to_group("level_manager")
	player = find_child("Jimothee", true, false) as CharacterBody2D

	if player == null:
		push_error("Could not find Jimothee!")


func _process(_delta: float) -> void:
	if not tutorial_complete or loading_level:
		return

	if Input.is_action_just_pressed("ui_accept"):
		start_game()


func _on_dumpster_body_entered(body: Node2D) -> void:
	if body.name != "Jimothee":
		return

	if tutorial_complete:
		return

	tutorial_complete = true
	show_completion_screen()


func _on_fall_zone_body_entered(body: Node2D) -> void:
	if body.name != "Jimothee":
		return

	if tutorial_complete:
		return

	var health = body.get_node_or_null("Health")

	if health != null:
		health.current_health = max(1, health.current_health - 1)
		health.update_health_ui()
		health.health_changed.emit(
			health.current_health,
			health.max_health
		)

	body.global_position = spawn_point.global_position
	body.velocity = Vector2.ZERO


func show_completion_screen() -> void:
	completion_ui = CanvasLayer.new()
	completion_ui.layer = 20
	add_child(completion_ui)

	var background := ColorRect.new()
	background.color = Color(0, 0, 0, 0.8)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	completion_ui.add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.add_child(center)

	var vertical := VBoxContainer.new()
	vertical.alignment = BoxContainer.ALIGNMENT_CENTER
	vertical.add_theme_constant_override("separation", 25)
	center.add_child(vertical)

	var complete_label := Label.new()
	complete_label.text = "TUTORIAL COMPLETE!"
	complete_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var enter_label := Label.new()
	enter_label.text = "PRESS ENTER TO START"
	enter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	if pixel_font != null:
		complete_label.add_theme_font_override("font", pixel_font)
		enter_label.add_theme_font_override("font", pixel_font)

	complete_label.add_theme_font_size_override("font_size", complete_font_size)
	enter_label.add_theme_font_size_override("font_size", restart_font_size)

	complete_label.add_theme_color_override("font_color", Color.GREEN)
	enter_label.add_theme_color_override("font_color", Color.WHITE)

	vertical.add_child(complete_label)
	vertical.add_child(enter_label)


func start_game() -> void:
	if loading_level:
		return

	if next_level_path.is_empty():
		push_error("Set the next level path in the Inspector!")
		return

	var loaded_scene := load(next_level_path) as PackedScene

	if loaded_scene == null:
		push_error("Could not load Level 1: " + next_level_path)
		return

	var viewport := get_parent() as SubViewport

	if viewport == null:
		push_error("Tutorial is not a direct child of GameViewport!")
		return

	loading_level = true

	var current_player := find_child("Jimothee", true, false) as CharacterBody2D
	var current_sprite: AnimatedSprite2D = null
	var current_health: Node = null
	var health_to_carry := -1

	if current_player != null:
		current_sprite = current_player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		current_health = current_player.get_node_or_null("Health")

		if current_health != null:
			health_to_carry = current_health.current_health

	var next_level := loaded_scene.instantiate()

	viewport.add_child(next_level)

	var next_player := next_level.find_child("Jimothee", true, false) as CharacterBody2D

	if next_player == null:
		push_error("Jimothee was not found in Level 1!")
		next_level.queue_free()
		loading_level = false
		return

	var next_sprite := next_player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

	if current_sprite != null and next_sprite != null:
		next_sprite.sprite_frames = current_sprite.sprite_frames

	var next_health := next_player.get_node_or_null("Health")

	if next_health != null and health_to_carry >= 0:
		next_health.current_health = clampi(
			health_to_carry,
			0,
			next_health.max_health
		)
		next_health.update_health_ui()
		next_health.health_changed.emit(
			next_health.current_health,
			next_health.max_health
		)

	if current_health != null:
		current_health.remove_health_ui()

	viewport.remove_child(self)
	queue_free()

	print("TUTORIAL REPLACED WITH LEVEL 1!")
