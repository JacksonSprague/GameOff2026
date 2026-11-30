
extends Camera2D

@export_group("Charge Jump Shake")
@export var shake_strength: float = 12.0
@export var shake_duration: float = 0.3
@export var shake_fade: float = 8.0

var shake_time: float = 0.0
var original_offset: Vector2


func _ready() -> void:
	original_offset = offset


func _process(delta: float) -> void:
	if shake_time > 0.0:
		shake_time -= delta

		var strength: float = shake_strength * min(
			shake_time / shake_duration * shake_fade,
			1.0
		)

		offset = original_offset + Vector2(
			randf_range(-strength, strength),
			randf_range(-strength, strength)
		)
	else:
		offset = original_offset


func shake_charge_jump() -> void:
	shake_time = shake_duration


func stop_shake() -> void:
	shake_time = 0.0
	offset = original_offset
