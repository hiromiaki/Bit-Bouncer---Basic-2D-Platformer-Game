extends CanvasLayer

onready var panel = $Panel

func _ready():
	visible = false
	
func _input(event):
	if event.is_action_pressed("ui_cancel"):  # This is "Esc" by default
		if get_tree().paused:
			resume_game()
		else:
			show_pause_menu()

func show_pause_menu():
	visible = true
	get_tree().paused = true

func resume_game():
	visible = false
	get_tree().paused = false

func _on_retrybutton_pressed():
	Global.reset_current_level_coins()
	visible = false
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quitbutton_pressed():
	visible = false
	get_tree().paused = false
	get_tree().change_scene("res://src/menus/star-menu.tscn")
