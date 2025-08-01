extends Area2D

const FILE_BEGIN = "res://src/Levels/LevelTemplate"

onready var anim_door = $AnimatedSprite
onready var success_sound = $"success-sound"

func _on_portal_body_entered(body):
	if body.is_in_group("player"):
		# 🔒 Disable player movement
		if body.has_method("set_can_move"):
			body.set_can_move(false)

		var current_scene = get_tree().current_scene
		var current_scene_path = current_scene.filename  # For Godot 3.5.3

		# Extract the level number
		var current_number = current_scene_path.get_file().get_basename().to_int()
		var next_level_path = FILE_BEGIN + str(current_number + 1) + ".tscn"

		if ResourceLoader.exists(next_level_path):
			success_sound.play()
			anim_door.play("open")

			var timer = Timer.new()
			timer.wait_time = success_sound.stream.get_length()
			timer.one_shot = true
			add_child(timer)
			timer.connect("timeout", self, "_on_success_timer_timeout", [next_level_path])
			timer.start()
		else:
			print("Next level not found: ", next_level_path)

func _on_success_timer_timeout(next_level_path):
	get_tree().change_scene(next_level_path)
