
extends Area2D

@export var pulse_amount: float = 0.12
@export var pulse_speed: float = 2.0

var collected := false
var animation_time: float = 0.0
var original_scale: Vector2

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	original_scale = sprite.scale
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if collected:
		return

	animation_time += delta * pulse_speed

	var pulse := 1.0 + sin(animation_time) * pulse_amount
	sprite.scale = original_scale * pulse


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
