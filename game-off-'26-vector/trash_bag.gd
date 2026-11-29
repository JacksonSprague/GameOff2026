
extends Area2D

var collected := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if collected:
		return

	if body.name != "Jimothee":
		return

	collected = true

	var level = get_tree().get_first_node_in_group("level_manager")

	if level != null:
		level.collect_trash_bag()

	queue_free()
