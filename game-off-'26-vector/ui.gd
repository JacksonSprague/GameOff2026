extends Control
class_name Player_UI

@onready var left_shift: Button = $CanvasLayer/VBoxContainer/HBoxContainer/LeftShift
@onready var right_shift: Button = $CanvasLayer/VBoxContainer/HBoxContainer/RightShift
@onready var left_timer: Timer = $left_timer
@onready var right_timer: Timer = $right_timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.



func shift_dir ():
	left_shift.modulate = Color.AQUA
	left_timer.start()

func shift_mag ():
	right_shift.modulate = Color.AQUA
	right_timer.start()


func _on_left_timer_timeout() -> void:
	left_shift.modulate = Color.WHITE


func _on_right_timer_timeout() -> void:
	right_shift.modulate = Color.WHITE
