extends Player # This ensures we have access to _play_current, sprite_2d, etc.

const GRAVITY = 890.0
var bot_jump_velocity = -600.0

@onready var sensor = $SensorArea
@onready var sensor_start_x = sensor.position.x
@onready var reset_timer = $ResetTimer

var farthest_right = 0

var direction = 1
@onready var original_direction = direction 
var revert_timer = 0.0 
# something about setting the timer pick within 1.0 and 0.0
func _ready():
	# 1. Get the internal animation prefix (e.g., "barb", "fant")
	var available_prefixes = CHAR_PREFIX.values()
	var random_prefix = available_prefixes.pick_random()

	print(random_prefix)
	
	# 2. Initialize character settings using parent methods
	# We use the prefix directly because your _play_current uses character_id
	set_character(random_prefix) 
	
	# Optional: If you need to initialize specific strings
	set_animation(random_prefix)
	
	$"/root/main/SceneObjects/Camera2D".process_mode = Node.PROCESS_MODE_DISABLED

func _process(_delta):
	farthest_right = max(position.x, farthest_right)
	$botCamera.limit_left = farthest_right - 600

func _physics_process(delta):
	
	# Gravity (Standard physics)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	update_sensors()

	# AI Logic: Jump if hitting an obstacle via SensorArea
	if is_on_floor():
		if sensor.has_overlapping_bodies():
			velocity.y = bot_jump_velocity

	# Turn around logic
	if is_on_wall():
		direction *= -1
		if direction != original_direction:
			revert_timer = randf_range(0.5, 1.0)
		else:
			revert_timer = 0.0

	if revert_timer > 0.0:
		revert_timer -= delta
		if revert_timer <= 0.0:
			direction = original_direction

	# Apply Movement
	velocity.x = direction * SPEED

	# Handle Visuals using inherited Player logic
	update_bot_animation()

	move_and_slide()

# Overriding take_damage so the bot doesn't die/trigger game over
func take_damage(_amount: int = 1, _source_pos: Vector2 = Vector2.ZERO):
	pass 

func update_sensors():
	sensor.position.x = abs(sensor_start_x) * direction

func update_bot_animation():
	# Flip the sprite based on direction
	sprite_2d.flip_h = direction < 0

	# Call the inherited helper from the Player script
	if not is_on_floor():
		_play_current("Jump")
	elif abs(velocity.x) > 1:
		_play_current("Run")
	else:
		_play_current("Idle")


func _on_reset_timer_timeout() -> void:
	get_tree().reload_current_scene()
	return
