extends Node2D

onready var score__label = $"CanvasLayer2/score-Label"
onready var background_music = $background_music
var bgMusicOn = true

func _ready():
	Global.set_current_level("Level1")

func update_music_stats():
	if bgMusicOn:
		if !background_music.playing:
			background_music.play()
			
func _process(delta):
	score__label.text = "Score: " + str(Global.get_total_score())
