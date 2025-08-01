extends Node2D

onready var background_music = $"background-music"
var bgMusicOn = true

func _ready():
	var cursor_texture = preload("res://assets/cursor_a.png")
	Input.set_custom_mouse_cursor(cursor_texture)
	update_music_stats()

func update_music_stats():
	if bgMusicOn:
		if !background_music.playing:
			background_music.play()

func _on_TextureButton_pressed():
	Global.reset_all_coins()
	get_tree().change_scene("res://src/Levels/LevelTemplate1.tscn")
