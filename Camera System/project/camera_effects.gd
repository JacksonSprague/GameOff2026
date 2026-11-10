extends Control

func _ready() -> void:
	# Make the entire effects layer ignore mouse input.
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Make every effect ignore mouse input.
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
