extends Area2D

var death_position = Vector2.ZERO

func _on_killzone_body_entered(body):
	if body.is_in_group("player"):
		body.die_mario_style()
		$"../CanvasLayer2/gameOver".show()

