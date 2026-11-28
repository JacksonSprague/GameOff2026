
extends Node

signal health_changed(current_health, max_health)
signal died

@export_group("Health")
@export var max_health: int = 3
@export var invincibility_time: float = 1.0

@export_group("Visuals")
@export var heart_size: int = 40

var current_health: int
var invincible: bool = false

var canvas: CanvasLayer
var hearts_label: Label


func _ready() -> void:
	current_health = max_health

	create_health_display()
	update_health_display()

	health_changed.emit(current_health, max_health)


func create_health_display() -> void:
	canvas = CanvasLayer.new()
	canvas.name = "HealthDisplay"
	canvas.layer = 10

	get_tree().root.add_child.call_deferred(canvas)

	hearts_label = Label.new()
	hearts_label.name = "Hearts"
	hearts_label.position = Vector2(25, 20)

	hearts_label.add_theme_font_size_override(
		"font_size", heart_size
	)

	hearts_label.add_theme_color_override(
		"font_color", Color.RED
	)

	hearts_label.add_theme_color_override(
		"font_shadow_color", Color.BLACK
	)

	hearts_label.add_theme_constant_override(
		"shadow_offset_x", 2
	)

	hearts_label.add_theme_constant_override(
		"shadow_offset_y", 2
	)

	canvas.add_child.call_deferred(hearts_label)


func update_health_display() -> void:
	if hearts_label == null:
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
	if invincible or current_health <= 0:
		return

	current_health = max(0, current_health - amount)

	update_health_display()
	health_changed.emit(current_health, max_health)

	print("Jimothee health: ", current_health, "/", max_health)

	if current_health <= 0:
		died.emit()
		print("Jimothee has been defeated!")
		return

	start_invincibility()


func heal(amount: int) -> void:
	if current_health <= 0:
		return

	current_health = min(max_health, current_health + amount)

	update_health_display()
	health_changed.emit(current_health, max_health)


func start_invincibility() -> void:
	invincible = true

	await get_tree().create_timer(invincibility_time).timeout

	invincible = false
