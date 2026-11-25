extends Node2D

func _on_enter_pressed():
	var level = load("res://Scenes/level_1.tscn").instantiate()

	var viewport = get_parent() as SubViewport

	for child in viewport.get_children():
		viewport.remove_child(child)
		child.queue_free()

	viewport.add_child(level)
