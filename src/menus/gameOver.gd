extends Control


func _on_restartbutton_pressed():
	Global.reset_current_level_coins()
	var current_scene = get_tree().current_scene
	get_tree().reload_current_scene()
