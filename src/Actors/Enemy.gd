extends "res://src/Actors/Actor.gd"

onready var anim_sprite = $enemy
onready var stomp_sfx = $"stomp-sfx"

func _ready():
	velocity.x = -speed.x
	anim_sprite.play("walk")  # Start playing walk animation

func _physics_process(delta):
	velocity.y += gravity * delta

	# Flip direction on wall contact
	if is_on_wall():
		velocity.x *= -1.0
		anim_sprite.flip_h = velocity.x > 0  # Flip sprite based on direction

	velocity.y = move_and_slide(velocity, FLOOR_NORMAL).y

func _on_stompDetector_body_entered(body: PhysicsBody2D) -> void:
	if body.global_position.y > get_node("stompDetector").global_position.y:
		return
	
	var stomp = stomp_sfx.duplicate()
	get_parent().add_child(stomp)
	stomp.play()
	
	get_node("CollisionShape2D").disabled = true
	queue_free()

