
extends Node2D

@export_group("Collectibles")
@export var total_trash_bags: int = 10

@export_group("Counter Appearance")
@export var counter_position := Vector2(1650, 20)
@export var counter_font_size: int = 24
@export var counter_color: Color = Color.WHITE

@onready var pickup_sound: AudioStreamPlayer = $PickupSound
@onready var win_sound: AudioStreamPlayer = $WinSound

var collected_trash_bags: int = 0
var counter_label: Label
var level_completed: bool = false


func _ready() -> void:
	add_to_group("level_manager")

	create_trash_counter()
	update_trash_counter()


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
	pickup_sound.play()
	if level_completed:
		return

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
	win_sound.play()
	if level_completed:
		return

	level_completed = true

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

	vertical.add_child(title)
	vertical.add_child(subtitle)
