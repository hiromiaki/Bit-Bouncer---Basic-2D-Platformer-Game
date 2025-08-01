extends Node2D

onready var score__label = $"CanvasLayer2/score-Label"

func _ready():
	Global.set_current_level("Level2")

func _process(delta):
	score__label.text = "Score: " + str(Global.get_total_score())

