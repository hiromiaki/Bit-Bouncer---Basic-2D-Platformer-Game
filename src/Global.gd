extends Node

var score = 0
var coins_per_level = {}
var current_level_name = ""

func set_current_level(level_name):
	current_level_name = level_name
	if not coins_per_level.has(level_name):
		coins_per_level[level_name] = 0

func add_coin():
	if current_level_name != "":
		coins_per_level[current_level_name] += 1
		score += 1

func reset_current_level_coins():
	if current_level_name != "":
		var lost_coins = coins_per_level[current_level_name]
		score -= lost_coins
		coins_per_level[current_level_name] = 0

func get_current_level_coins():
	if current_level_name in coins_per_level:
		return coins_per_level[current_level_name]
	return 0

func get_level_coins(level_name):
	if level_name in coins_per_level:
		return coins_per_level[level_name]
	return 0

func get_total_score():
	var total = 0
	for coins in coins_per_level.values():
		total += coins
	return total

func reset_all_coins():
	coins_per_level.clear()
	score = 0

