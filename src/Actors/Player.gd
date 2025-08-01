extends Actor

export var stomp_impulse := 1000.0
export var max_jumps := 2

onready var anim_sprite = $Player
onready var trail = $trail
onready var collision = $CollisionShape2D
onready var jump_sfx = $"jump-sfx"
onready var die_sfx = $"die-sfx"

var jumps_left := 0
var trail_points := 30
var trail_update_interval := 0.05
var time_since_last_update := 0.0

var is_dying := false
var death_velocity := Vector2.ZERO
var death_timer := 0.0
var death_duration := 1.5

var wind_force := Vector2.ZERO
var can_move := true  # 🔒 New variable to allow/stop movement

func _ready():
	jumps_left = max_jumps

	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(1.0, 1.0, 1.0, 1.0))
	gradient.add_point(1.0, Color(1.0, 0.5, 0.0, 0.1))
	trail.gradient = gradient

	trail.set_as_toplevel(true)
	trail.global_position = Vector2.ZERO
	trail.add_point(to_global(Vector2.ZERO))

func _physics_process(delta):
	if is_dying or not can_move:
		if is_dying:
			death_velocity.y += gravity * delta
			position += death_velocity * delta
			death_timer += delta
			if death_timer >= death_duration:
				queue_free()
		return

	var is_jump_interrupted: bool = Input.is_action_just_released("jump") and velocity.y < 0.0

	if is_on_floor():
		jumps_left = max_jumps

	var direction := get_direction()
	velocity = calculate_move_velocity(velocity, direction, speed, is_jump_interrupted, delta)
	velocity += wind_force * delta
	velocity = move_and_slide(velocity, FLOOR_NORMAL)

	update_animation(direction)

	if velocity.length() < 10:
		velocity = Vector2.ZERO
		update_trail()

func _process(delta):
	if is_dying or not can_move:
		return

	time_since_last_update += delta
	if time_since_last_update >= trail_update_interval:
		update_trail()
		time_since_last_update = 0.0

func update_trail():
	if not trail:
		return

	var global_pos = to_global(Vector2.ZERO)
	trail.add_point(global_pos)

	if trail.get_point_count() > trail_points:
		trail.remove_point(0)

	var speed = velocity.length()
	var hue = clamp(speed / 1000.0, 0.0, 0.3)
	trail.default_color = Color.from_hsv(hue, 0.8, 0.8, 0.5)
	trail.width = clamp(speed / 100.0, 1.0, 5.0)

func get_direction() -> Vector2:
	var x_dir = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var y_dir = 1.0

	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or jumps_left > 0:
			y_dir = -1.0
			jumps_left -= 1
			if jump_sfx:
				jump_sfx.play()

	return Vector2(x_dir, y_dir)

func update_animation(direction: Vector2):
	if not is_on_floor():
		anim_sprite.play("jump")
	elif direction.x != 0:
		anim_sprite.play("walk")
	else:
		anim_sprite.play("idle")

	anim_sprite.flip_h = direction.x < 0

func calculate_move_velocity(
	linear_velocity: Vector2,
	direction: Vector2,
	speed: Vector2,
	is_jump_interrupted: bool,
	delta: float
) -> Vector2:
	var new_velocity := linear_velocity
	new_velocity.x = speed.x * direction.x
	new_velocity.y += gravity * delta

	if direction.y == -1.0:
		new_velocity.y = speed.y * direction.y

	if is_jump_interrupted:
		new_velocity.y = 0.0

	return new_velocity

func _on_EnemyDetector_area_entered(area):
	velocity = calculate_stomp_velocity(velocity, stomp_impulse)
	jumps_left = max_jumps
	
func calculate_stomp_velocity(linear_velocity: Vector2, impulse: float) -> Vector2:
	var out := linear_velocity
	out.y = -impulse
	return out

func _on_EnemyDetector_body_entered(body):
	die_mario_style()

func die_mario_style():
	if is_dying:
		return

	is_dying = true

	var temp_sfx = AudioStreamPlayer.new()
	temp_sfx.stream = die_sfx.stream
	temp_sfx.volume_db = die_sfx.volume_db
	get_parent().add_child(temp_sfx)
	temp_sfx.play()
	temp_sfx.connect("finished", temp_sfx, "queue_free")

	set_process_input(false)
	set_physics_process(true)
	velocity = Vector2.ZERO
	death_velocity = Vector2(0, -200)
	death_timer = 0.0

	if collision:
		collision.disabled = true

	if anim_sprite:
		anim_sprite.play("idle")

	trail.queue_free()

func bounce(force: float):
	velocity.y = -force

# 🌀 FAN support
func apply_wind_force(force: Vector2):
	wind_force = force

func stop_wind_force():
	wind_force = Vector2.ZERO

# ✅ New method to externally control movement
func set_can_move(value: bool):
	can_move = value
