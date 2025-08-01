extends Node2D

onready var flag = $flag
onready var tween = $Tween
onready var area = $Area2D
onready var slide_sfx = $"slide-sfx"

# Pole positions (adjust these based on your scene layout)
var pole_top_y = 0.0
var pole_bottom_y = 0.0

# Durations
var flag_slide_duration = 1.5
var player_slide_duration = 1.5

# State
var player_sliding = false

func _ready():
	pole_top_y = position.y - 20  # pole top (since pole height = 20)
	pole_bottom_y = position.y + 5  # ground or player landing position

	area.connect("body_entered", self, "_on_body_entered")

func _on_body_entered(body):
	if player_sliding:
		return

	if body.is_in_group("player"):
		player_sliding = true

		# Play slide sound effect
		if slide_sfx:
			slide_sfx.play()

		# Disable Area2D to prevent re-trigger
		area.set_monitoring(false)
		area.set_collision_mask_bit(0, false)

		# Stop player control
		if body.has_method("disable_controls"):
			body.disable_controls()
		else:
			body.set_physics_process(false)
			body.set_process(false)

		# Align player X to pole
		var aligned_position = body.position
		aligned_position.x = position.x
		body.position = aligned_position

		# Slide player down + slight X offset (optional)
		var player_target_pos = Vector2(position.x + 5, pole_bottom_y)
		tween.interpolate_property(
			body, "position",
			body.position, player_target_pos,
			player_slide_duration,
			Tween.TRANS_LINEAR,
			Tween.EASE_IN_OUT
		)

		# Slide flag only from -120 to -62
		tween.interpolate_property(
			flag, "position:y",
			flag.position.y,
			-62,
			flag_slide_duration,
			Tween.TRANS_LINEAR,
			Tween.EASE_IN_OUT
		)

		tween.start()
		tween.connect("tween_all_completed", self, "_on_slide_complete", [body])

func _on_slide_complete(body):
	yield(get_tree().create_timer(0.2), "timeout")

	# Re-enable player control
	if body.has_method("enable_controls"):
		body.enable_controls()
	else:
		body.set_physics_process(true)
		body.set_process(true)

	player_sliding = false
