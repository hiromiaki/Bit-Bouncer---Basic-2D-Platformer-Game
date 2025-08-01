extends Node2D

onready var score__label = $"CanvasLayer2/score-Label"
onready var chest = $chest
onready var interact_label = $"CanvasLayer3/interact-label"
onready var player = $Player
onready var end_scene = $"end-scene"
onready var totals_coins = $"end-scene/totalsCoins"

var is_near_box = false
var interacting = false

func _ready():
	Global.set_current_level("Level3")
	interact_label.visible = false
	end_scene.visible = false

func _process(delta):
	check_near_box()
	score__label.text = "Score: " + str(Global.get_total_score())
	
	if is_near_box and !interacting:
		interact_label.visible = true
	else:
		interact_label.visible = false
	
	if is_near_box and Input.is_action_just_pressed("interact") and not interacting:
		interacting = true
		end_scene.visible = true
		totals_coins.text = "TOTAL COINS COLLECTED: " + str(Global.get_total_score())

func check_near_box():
	if player and chest:
		is_near_box = player.global_position.distance_to(chest.global_position) < 100
	else:
		is_near_box = false

func _on_playagainbutton_pressed():
	Global.score = 0
	get_tree().change_scene("res://src/menus/star-menu.tscn")

func _on_quitbutton_pressed():
	get_tree().quit()
