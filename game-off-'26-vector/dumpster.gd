
extends Area2D

var unlocked: bool = false
var completed: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("level_dumpster")
	body_entered.connect(_on_body_entered)

	# Start with a locked appearance.
	sprite.modulate = Color(0.55, 0.55, 0.55)


func unlock() -> void:
	unlocked = true

	# Change appearance when all bags are collected.
	sprite.modulate = Color.WHITE

	print("DUMPSTER UNLOCKED!")


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Jimothee":
		return

	if completed:
		return

	if not unlocked:
		print("Collect all 10 trash bags first!")
		return

	completed = true

	var level = get_tree().get_first_node_in_group(
        "level_manager"
	)

	if level != null:
		level.complete_level()
