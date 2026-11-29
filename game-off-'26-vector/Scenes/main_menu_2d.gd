
extends Node2D

@export_group("Secret Character")
@export var alternate_sprite_frames: SpriteFrames

var alternate_character_unlocked: bool = false


func unlock_secret_character() -> void:
	alternate_character_unlocked = true
	print("SECRET CHARACTER UNLOCKED!")


func _on_enter_pressed() -> void:
	var level = load("res://Scenes/level_1.tscn").instantiate()

	var viewport = get_parent() as SubViewport

	for child in viewport.get_children():
		viewport.remove_child(child)
		child.queue_free()

	viewport.add_child(level)

	if alternate_character_unlocked:
		var player = level.find_child("Jimothee", true, false)

		if player != null:
			var sprite = player.find_child(
				"AnimatedSprite2D",
				true,
				false
			) as AnimatedSprite2D

			if sprite != null and alternate_sprite_frames != null:
				sprite.sprite_frames = alternate_sprite_frames
				print("Playing as secret character!")
			else:
				push_warning("Alternate SpriteFrames not assigned!")
		else:
			push_warning("Could not find Jimothee!")
