
extends Area2D

@export var heal_amount: int = 1
@export var pulse_amount: float = 0.12
@export var pulse_speed: float = 2.0

@onready var pickup_sound: AudioStreamPlayer = $PickupSound
@onready var sprite: Sprite2D = $Sprite2D

var collected: bool = false
var animation_time: float = 0.0
var original_scale: Vector2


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

	var health = body.get_node_or_null("Health")

	if health == null:
		return

	if health.current_health >= health.max_health:
		return

	collected = true
	monitoring = false

	health.heal(heal_amount)
	pickup_sound.play()

	visible = false

	await pickup_sound.finished

	queue_free()
