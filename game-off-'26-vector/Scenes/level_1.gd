
extends Node2D

@export_group("Collectibles")
@export var total_trash_bags: int = 1

@export_group("Counter Appearance")
@export var counter_position := Vector2(1650, 20)
@export var counter_font_size: int = 24
@export var counter_color: Color = Color.WHITE

@export_group("Level Progression")
@export var next_level_scene: PackedScene

@onready var pickup_sound: AudioStreamPlayer = $PickupSound
@onready var win_sound: AudioStreamPlayer = $WinSound

var collected_trash_bags: int = 0
var counter_label: Label
var level_completed: bool = false


func _ready() -> void:
	add_to_group("level_manager")

	create_trash_counter()
	update_trash_counter()


func _process(_delta: float) -> void:
	if not level_completed:
		return

	if Input.is_action_just_pressed("ui_accept"):
		load_next_level()


func create_trash_counter() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "CollectibleUI"
	canvas.layer = 5
	add_child(canvas)

	counter_label = Label.new()
	counter_label.name = "TrashCounter"
	counter_label.position = counter_position

	counter_label.add_theme_font_size_override(
		"font_size",
		counter_font_size
	)

	counter_label.add_theme_color_override(
		"font_color",
		counter_color
	)

	counter_label.add_theme_color_override(
		"font_shadow_color",
		Color.BLACK
	)

	counter_label.add_theme_constant_override(
		"shadow_offset_x", 3
	)

	counter_label.add_theme_constant_override(
		"shadow_offset_y", 3
	)

	canvas.add_child(counter_label)


func collect_trash_bag() -> void:
	if level_completed:
		return

	pickup_sound.play()

	collected_trash_bags = min(
		collected_trash_bags + 1,
		total_trash_bags
	)

	update_trash_counter()

	print(
		"Trash bags: ",
		collected_trash_bags,
		"/",
		total_trash_bags
	)

	if collected_trash_bags >= total_trash_bags:
		all_trash_collected()


func update_trash_counter() -> void:
	if not is_instance_valid(counter_label):
		return

	counter_label.text = "TRASH: %d / %d" % [
		collected_trash_bags,
		total_trash_bags
	]


func all_trash_collected() -> void:
	print("ALL TRASH COLLECTED! DUMPSTER UNLOCKED!")

	var dumpster = get_tree().get_first_node_in_group(
		"level_dumpster"
	)

	if dumpster != null:
		dumpster.unlock()
	else:
		push_warning("Could not find the Dumpster!")


func complete_level() -> void:
	if level_completed:
		return

	level_completed = true
	win_sound.play()

	print("LEVEL COMPLETED!")

	show_victory_screen()


func show_victory_screen() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "VictoryUI"
	canvas.layer = 20
	add_child(canvas)

	var background := ColorRect.new()
	background.color = Color(0, 0, 0, 0.85)
	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	canvas.add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	background.add_child(center)

	var vertical := VBoxContainer.new()
	vertical.alignment = BoxContainer.ALIGNMENT_CENTER
	vertical.add_theme_constant_override(
		"separation", 25
	)
	center.add_child(vertical)

	var title := Label.new()
	title.text = "LEVEL COMPLETE!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	title.add_theme_font_size_override(
		"font_size", 144
	)
	title.add_theme_color_override(
		"font_color", Color.GREEN
	)

	var subtitle := Label.new()
	subtitle.text = "JIMOTHEE FOUND ALL THE TRASH!"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	subtitle.add_theme_font_size_override(
		"font_size", 60
	)
	subtitle.add_theme_color_override(
		"font_color", Color.WHITE
	)

	var continue_label := Label.new()
	continue_label.text = "PRESS ENTER TO CONTINUE"
	continue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	continue_label.add_theme_font_size_override(
		"font_size", 42
	)
	continue_label.add_theme_color_override(
		"font_color", Color.YELLOW
	)

	vertical.add_child(title)
	vertical.add_child(subtitle)
	vertical.add_child(continue_label)





func load_next_level() -> void:
	if next_level_scene == null:
		push_error("Level 2 scene has not been assigned!")
		return

	var viewport := get_parent() as SubViewport

	if viewport == null:
		push_error("Could not find the GameViewport!")
		return

	var health_to_carry: int = -1
	var sprite_frames_to_carry: SpriteFrames = null

	var current_player = find_child("Jimothee", true, false)
	var current_health = null

	if current_player != null:
		var current_sprite = current_player.find_child(
			"AnimatedSprite2D", true, false
		) as AnimatedSprite2D

		if current_sprite != null:
			sprite_frames_to_carry = current_sprite.sprite_frames

		current_health = current_player.get_node_or_null("Health")

		if current_health != null:
			health_to_carry = current_health.current_health

	var next_level := next_level_scene.instantiate()

	viewport.add_child(next_level)

	var next_player = next_level.find_child(
		"Jimothee", true, false
	)

	if next_player != null:
		if sprite_frames_to_carry != null:
			var next_sprite = next_player.find_child(
				"AnimatedSprite2D", true, false
			) as AnimatedSprite2D

			if next_sprite != null:
				next_sprite.sprite_frames = sprite_frames_to_carry

		var next_health = next_player.get_node_or_null("Health")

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

	print("LEVEL 2 LOADED WITH HEALTH AND CHARACTER CARRIED OVER!")
