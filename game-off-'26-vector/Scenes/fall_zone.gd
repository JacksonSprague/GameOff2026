
extends Area2D

var player_respawning: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if player_respawning:
		return

	if body.name != "Jimothee":
		return

	player_respawning = true

	var health = body.get_node_or_null("Health")

	if health == null:
		push_warning("Jimothee has no Health node!")
		player_respawning = false
		return

	var level = get_tree().get_first_node_in_group(
        "level_manager"
	)

	if level == null:
		push_warning("Level manager not found!")
		player_respawning = false
		return

	# Lose one heart.
	health.take_damage(1)

	# Stop movement and return to spawn.
	body.velocity = Vector2.ZERO
	body.global_position = level.get_node(
        "RespawnPoint"
	).global_position

	# Prevent repeated fall detection during respawn.
	await get_tree().create_timer(0.5).timeout

	player_respawning = false
