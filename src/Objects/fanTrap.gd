extends Node2D

export (Vector2) var wind_force = Vector2(1000, 0) # adjust force & direction
onready var wind_area = $windArea

func _ready():
	wind_area.connect("body_entered", self, "_on_body_entered")
	wind_area.connect("body_exited", self, "_on_body_exited")

func _on_body_entered(body):
	if body.is_in_group("player"):
		if not body.has_method("apply_wind_force"):
			print("Player does not support wind!")
		else:
			body.apply_wind_force(wind_force)

func _on_body_exited(body):
	if body.is_in_group("player"):
		if body.has_method("stop_wind_force"):
			body.stop_wind_force()


