
extends Area2D

@export var speed: float = 300.0
@export var lifetime: float = 3.0
@export var damage: int = 1

var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	body_entered.connect(_on_body_entered)

	get_tree().create_timer(lifetime).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation = direction.angle()


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Jimothee":
		var health = body.get_node_or_null("Health")

		if health != null:
			health.take_damage(damage)
		else:
			print("ERROR: Jimothee has no Health node!")

		queue_free()
