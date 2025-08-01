extends Area2D

onready var anim_player = $AnimationPlayer
onready var coin_sfx = $"coin-sfx"

func _ready():
	connect("body_entered", self, "_on_body_entered")

func _on_body_entered(body):
	if body.is_in_group("player"):
		Global.add_coin()
		
		set_monitoring(false)
		set_collision_mask_bit(0, false)

		var sfx_player = AudioStreamPlayer.new()
		sfx_player.stream = coin_sfx.stream
		get_parent().add_child(sfx_player)
		sfx_player.play()
		sfx_player.connect("finished", sfx_player, "queue_free")
		
		anim_player.play("picked")
		
		anim_player.connect("animation_finished", self, "_on_fade_out_finished")

func _on_fade_out_finished(anim_name):
	if anim_name == "picked":
		queue_free()
