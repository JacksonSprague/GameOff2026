
extends Node

signal health_changed(current_health, max_health)
signal died

@export_group("System Toggles")
@export var health_enabled: bool = true
@export var health_ui_enabled: bool = true
@export var invincibility_enabled: bool = true
@export var damage_animation_enabled: bool = true
@export var damage_sound_enabled: bool = true
@export var game_over_enabled: bool = true
@export var game_over_sound_enabled: bool = true

@export_group("Health")
@export var max_health: int = 5
@export var invincibility_time: float = 1.0

@export_group("Damage Animation")
@export var blink_interval: float = 0.1

@export_group("Health UI")
@export var heart_size: int = 40

@export_group("Game Over")
@export var game_over_delay: float = 2.0
@export var pixel_font: Font
@export var game_over_font_size: int = 32
@export var restart_font_size: int = 12
@export_file("*.tscn") var level_one_scene_path: String = "res://Scenes/level_1.tscn"

@onready var player: CharacterBody2D = get_parent()
@onready var sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D")
@onready var hurt_sound: AudioStreamPlayer = $"../../HurtSound"
@onready var game_over_sound: AudioStreamPlayer = $"../../GameOverSound"

var current_health: int
var invincible: bool = false
var game_over: bool = false
var can_restart: bool = false

var game_root: Node
var canvas_layer: CanvasLayer
var ui_root: Control
var hearts_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	current_health = max_health

	if health_ui_enabled:
		create_health_ui()
		update_health_ui()

	health_changed.emit(current_health, max_health)

	print("Health system started.")


func create_health_ui() -> void:
	var viewport := player.get_viewport()

	canvas_layer = CanvasLayer.new()
	canvas_layer.name = "GameplayCanvas_" + str(player.get_instance_id())
	canvas_layer.layer = 10
	canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	viewport.add_child(canvas_layer)

	ui_root = Control.new()
	ui_root.name = "GameplayUI"
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas_layer.add_child(ui_root)

	hearts_label = Label.new()
	hearts_label.name = "Hearts"
	hearts_label.position = Vector2(30, 25)

	hearts_label.add_theme_font_size_override("font_size", heart_size)
	hearts_label.add_theme_color_override("font_color", Color.RED)
	hearts_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	hearts_label.add_theme_constant_override("shadow_offset_x", 2)
	hearts_label.add_theme_constant_override("shadow_offset_y", 2)

	ui_root.add_child(hearts_label)


func update_health_ui() -> void:
	if not health_ui_enabled:
		return

	if not is_instance_valid(hearts_label):
		return

	var heart_text := ""

	for i in range(max_health):
		if i < current_health:
			heart_text += "♥"
		else:
			heart_text += "♡"

		if i < max_health - 1:
			heart_text += "  "

	hearts_label.text = heart_text


func take_damage(amount: int) -> void:
	if not health_enabled or amount <= 0:
		return

	if invincible or game_over or current_health <= 0:
		return

	current_health = max(0, current_health - amount)

	update_health_ui()
	health_changed.emit(current_health, max_health)

	print("Jimothee health: ", current_health, "/", max_health)

	if current_health <= 0:
		died.emit()

		if game_over_enabled:
			show_game_over()

		return

	if invincibility_enabled:
		start_invincibility()

	if damage_sound_enabled and is_instance_valid(hurt_sound):
		hurt_sound.play()


func heal(amount: int) -> void:
	if not health_enabled or amount <= 0:
		return

	if game_over or current_health <= 0:
		return

	current_health = min(max_health, current_health + amount)

	update_health_ui()
	health_changed.emit(current_health, max_health)


func start_invincibility() -> void:
	invincible = true

	if damage_animation_enabled:
		damage_animation()

	await get_tree().create_timer(invincibility_time, true).timeout

	if game_over:
		return

	invincible = false

	if is_instance_valid(sprite):
		sprite.visible = true
		sprite.modulate = Color.WHITE


func damage_animation() -> void:
	var elapsed := 0.0
	var blink_on := true

	while elapsed < invincibility_time:
		if game_over or not is_instance_valid(sprite):
			return

		if blink_on:
			sprite.modulate = Color(1.0, 0.2, 0.2, 1.0)
		else:
			sprite.modulate = Color(1.0, 1.0, 1.0, 0.3)

		sprite.visible = true

		await get_tree().create_timer(blink_interval, true).timeout

		elapsed += blink_interval
		blink_on = not blink_on

	if is_instance_valid(sprite):
		sprite.visible = true
		sprite.modulate = Color.WHITE


func show_game_over() -> void:
	if game_over:
		return

	game_over = true

	if game_over_sound_enabled and is_instance_valid(game_over_sound):
		game_over_sound.play()

	var viewport := player.get_viewport()
	game_root = player

	while game_root.get_parent() != viewport:
		game_root = game_root.get_parent()

	game_root.process_mode = Node.PROCESS_MODE_DISABLED

	var background := ColorRect.new()
	background.name = "GameOverBackground"
	background.color = Color(0, 0, 0, 0.85)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ui_root.add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.add_child(center)

	var vertical := VBoxContainer.new()
	vertical.alignment = BoxContainer.ALIGNMENT_CENTER
	vertical.add_theme_constant_override("separation", 30)
	center.add_child(vertical)

	var lose_label := Label.new()
	lose_label.text = "YOU LOSE"
	lose_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var restart_label := Label.new()
	restart_label.text = ""
	restart_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	if pixel_font != null:
		lose_label.add_theme_font_override("font", pixel_font)
		restart_label.add_theme_font_override("font", pixel_font)

	lose_label.add_theme_font_size_override("font_size", game_over_font_size)
	lose_label.add_theme_color_override("font_color", Color.RED)

	restart_label.add_theme_font_size_override("font_size", restart_font_size)
	restart_label.add_theme_color_override("font_color", Color.WHITE)

	vertical.add_child(lose_label)
	vertical.add_child(restart_label)

	await get_tree().create_timer(game_over_delay, true).timeout

	if not is_instance_valid(restart_label):
		return

	restart_label.text = "PRESS ENTER TO TRY AGAIN"
	can_restart = true


func _process(_delta: float) -> void:
	if not game_over or not can_restart:
		return

	if Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER):
		restart_game()


func restart_game() -> void:
	if not game_over or not can_restart:
		return

	can_restart = false

	if level_one_scene_path.is_empty():
		push_error("Assign the Level 1 scene path!")
		can_restart = true
		return

	var packed_scene := load(level_one_scene_path) as PackedScene

	if packed_scene == null:
		push_error("Could not load scene: " + level_one_scene_path)
		can_restart = true
		return

	var viewport := player.get_viewport()
	var new_game := packed_scene.instantiate()

	viewport.add_child(new_game)

	if is_instance_valid(canvas_layer):
		canvas_layer.queue_free()

	if is_instance_valid(game_root):
		game_root.queue_free()


func remove_health_ui() -> void:
	if is_instance_valid(canvas_layer):
		canvas_layer.queue_free()
