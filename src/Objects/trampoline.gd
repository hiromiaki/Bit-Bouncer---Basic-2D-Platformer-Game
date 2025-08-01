extends Area2D

export var bounce_force := 1400.0  # Adjust this for bounce height

onready var tramp_anim = $tramp  # This is your AnimatedSprite node
onready var bounce_sfx = $"bounce-sfx"

func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("body_exited", self, "_on_body_exited")

	# Start with idle animation
	if tramp_anim and tramp_anim.frames.has_animation("idle"):
		tramp_anim.play("idle")

func _on_body_entered(body):
	if body.is_in_group("player"):
		if body.has_method("bounce"):
			bounce_sfx.play()
			body.bounce(bounce_force)
			tramp_anim.play("bounce")

func _on_body_exited(body):
	if body.is_in_group("player"):
		if tramp_anim and tramp_anim.frames.has_animation("idle"):
			tramp_anim.play("idle")
