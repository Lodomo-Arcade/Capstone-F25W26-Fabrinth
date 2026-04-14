class_name Player

extends CharacterBody2D

@export var player_index: int = 1
const SPEED = 400.0
const JUMP_VELOCITY = -900.0

@export var invuln_time: float = 0.5          # seconds of i-frames after being hit
@export var hurt_anim_time: float = 0.25      # seconds to force the Hit animation
@export var knockback_strength: float = -220.0 # horizontal knockback impulse
@export var knockback_up: float = 220.0       # vertical pop (set 0 to disable)
@export var knockback_decay: float = 1600.0   # how fast knockback fades

@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
#@onready var leftray: RayCast2D = $LeftRay
#@onready var rightray: RayCast2D = $RightRay
@onready var hitbox: CollisionShape2D = $CollisionShape2D
#@onready var game_manager = %GameManager
@onready var game_manager: Node = get_node_or_null("/root/main/GameManager")
#@onready var hearts := get_node("/root/main/UI/Hearts")
@onready var hearts: Node = null
var last_bar_x = 0
var max_health = 3
var health = 3
var combo_count = 0         # how many enemies killed in the current combo
var combo_timer = 0.0       # resets when player hits the ground
const COMBO_RESET_TIME = 1.0  # 1 second after leaving enemy or hitting ground
var collectible_count = 0

var has_earned_powerup := false
var powerup_active = false
var has_freeze_gun = false

var dead := false
var damage_taken: bool

# State Timers
var invulnerable: bool = false
var invuln_timer: float = 0.0
var hurt_timer: float = 0.0
# knockback velocity that decays over time
var knockback_vel: Vector2 = Vector2.ZERO

# Animation Setting Variables needed for Character Selection -> apply 'skin'
var player_model: StringName
var run_anim: StringName
var idle_anim: StringName
var jump_anim: StringName
var hit_anim: StringName
var slide_anim: StringName
var crouch_anim: StringName


# Variable for off screen detection
@onready var vis := $VisibleOnScreenNotifier2D

signal bullet_shot(bullet)
@onready var muzzle = $Muzzle
var bullet_scene = preload("res://scenes/bullet.tscn")
var shoot_cd = false
var rate_of_fire = 0.15

@onready var laser_sound: AudioStreamPlayer = get_node_or_null("Laser")

# selection name -> animation prefix used in SpriteFrames
const CHAR_PREFIX := {
	"barb": "barb",
	"karla": "karla",
	"bruce": "bruce",
	"kevin": "kevin",
	"jesse": "jesse",
	"lorenzo": "lorenzo",
}
# note: need to catch the p1_model/p2_model StringName here
# 		read the information and
var character_id: String = "karla" # default (karla) maybe has to be empty


func action_for(suffix: String) -> String:
	return "p%d_%s" % [player_index, suffix]

func set_hearts(h: Node) -> void:
	hearts = h
	if hearts and hearts.has_method("set_character"):
		hearts.set_character(character_id, player_index)  # ← pass chosen character
	if hearts and hearts.has_method("update_hearts"):
		hearts.update_hearts(health)

func _ready():
	#vis.screen_exited.connect("_on_screen_exited")
	return

func _process(_delta):
	if Input.is_action_just_pressed(action_for("shoot")):
		if powerup_active and Input.is_action_pressed(action_for("shoot")):
			if !shoot_cd:
				shoot_cd = true
				shoot_bullet()
				await get_tree().create_timer(rate_of_fire).timeout
				shoot_cd = false
				
	if Input.is_action_just_pressed(action_for("power")) and has_earned_powerup:
		activate_powerup()

func grant_powerup() -> void:
	has_earned_powerup = true
	print("Powerup earned! Press power to activate.")
	
	if game_manager and game_manager.has_method("show_powerup_icon"):
		game_manager.show_powerup_icon(player_index)
	
func shoot_bullet():
	var b = bullet_scene.instantiate()
	
	b.global_position = muzzle.global_position
	
	# Set direction based on facing
	b.direction = -1 if sprite_2d.flip_h else 1
	
	# Pass freeze state into bullet
	#b.is_freeze_bullet = powerup_active
	get_tree().current_scene.add_child(b)
	b.get_node("bulletSprite").flip_h = sprite_2d.flip_h
	
	if laser_sound:
		laser_sound.play()
	
	emit_signal("bullet_shot", b)

func _physics_process(delta: float) -> void:
	if detect_crouch():
		$CollisionShape2D.disabled = true
		$SlideShape.disabled = false
	else:
		$CollisionShape2D.disabled = false
		$SlideShape.disabled = true
	
	if dead:
		set_collision_layer_value(1, false)
		set_collision_layer_value(2, false)
		set_collision_mask_value(1, false)
		set_collision_mask_value(2, false)
		_play_current("Hit")
		velocity.x = 0
		velocity += get_gravity() * delta
		move_and_slide()
		return

	if invulnerable:
		invuln_timer -= delta
		if invuln_timer <= 0.0:
			invulnerable = false

	if hurt_timer > 0.0:
		hurt_timer -= delta


	if not is_on_floor():
		velocity += get_gravity() * delta

	# If knockback is active, reduce control a bit (tweak as desired)
	var _control_mult := 1.0
	if knockback_vel.length() > 1.0:
		_control_mult = 0.25

	var direction := Input.get_axis(action_for("left"), action_for("right"))
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, 50)
	if Input.is_action_just_pressed(action_for("up")) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if is_on_floor() and combo_count > 0:
		combo_count = 0
		combo_timer = 0

	# apply knockback on top of movement 
	velocity += knockback_vel
	# decay knockback toward zero
	knockback_vel = knockback_vel.move_toward(Vector2.ZERO, knockback_decay * delta)


	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#var direction := Input.get_axis("left", "right")
	#if direction:
		#velocity.x = direction * SPEED
	#else:
		#velocity.x = move_toward(velocity.x, 0, 50)

	move_and_slide()

	# Only flip the sprite when actually moving
	if velocity.x > 1:
		sprite_2d.flip_h = false  # facing right
		muzzle.position.x = abs(muzzle.position.x)
	elif velocity.x < -1:
		sprite_2d.flip_h = true   # facing left
		muzzle.position.x = -abs(muzzle.position.x) 
	
	if global_position.x > last_bar_x:
		last_bar_x = global_position.x
		#game_manager.add_point_distance()
	
	if global_position.x > last_bar_x:
		last_bar_x = global_position.x
		#game_manager.add_point_distance()
	
	if combo_count > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			combo_count = 0
			

	# Force hurt animation during physics frames while hurt_timer is active
	if hurt_timer > 0.0:
		_play_current("Hit")
		return

	# Animations LAST (now velocity is correct)
	if not is_on_floor():
		_play_current("Jump")
	elif detect_slide():
		_play_current("Slide")
	elif detect_crouch():
		_play_current("Crouch")
	elif abs(velocity.x) > 1:
		_play_current("Run")
	else:
		_play_current("Idle")


	# Checking during the physics frames to check
	# if the player character model is currently on-screen
	#if not vis.is_on_screen():
		#call_deferred("_on_screen_exited")
	# Don't instantly kill a freshly spawned player just because the notifier
	# hasn't settled yet. Only count it as death if they actually fall below the map.
	if global_position.y > 1200:
		call_deferred("_on_screen_exited")


func take_damage(_amount: int = 1, source_pos: Vector2 = Vector2.ZERO) -> void:
	if dead:
		return
	if invulnerable:
		return
	
	health -= 1
	health = max(health, 0)

	# start hurt + i-frames
	invulnerable = true
	invuln_timer = invuln_time
	hurt_timer = hurt_anim_time
	
	if hearts and hearts.has_method("update_hearts"):
		hearts.update_hearts(health)
	else:
		push_warning("Hearts node not assigned or not found!")
	
	# Knockback direction away from source
	var kb_dir := (global_position - source_pos)
	if kb_dir.length() < 0.001:
		# fallback: push opposite facing direction if source unknown
		kb_dir = Vector2.LEFT if not sprite_2d.flip_h else Vector2.RIGHT
	else:
		kb_dir = kb_dir.normalized()

	# Apply knockback as a decaying extra velocity
	knockback_vel = Vector2(kb_dir.x * knockback_strength, 0.0)
	if knockback_up > 0.0:
		# small upward pop; don't override a stronger upward motion
		velocity.y = min(velocity.y, -knockback_up)
	
	# Death Check
	if health <= 0:
		dead = true
		if game_manager and game_manager.has_method("player_died"):
			game_manager.player_died(player_index)
		elif game_manager and game_manager.has_method("trigger_game_over"):
			game_manager.trigger_game_over()

func detect_slide() -> bool:
	var is_slide: bool = false
	var right_pressed: bool = Input.is_action_pressed(action_for("right"))
	var left_pressed: bool = Input.is_action_pressed(action_for("left"))

	# Checking for whether or not crouch input is pressed
	if detect_crouch() and (left_pressed or right_pressed):	
		is_slide = true
	return is_slide

func detect_crouch() -> bool:
	var is_crouch: bool = false
	var would_hit_head = false
	var down_pressed: bool = Input.is_action_pressed(action_for("down"))
	var animation = sprite_2d.animation
	if animation.ends_with("Crouch") or animation.ends_with("Slide"):
		for body in $HeadHitter.get_overlapping_bodies():
			if body is TileMapLayer:
				would_hit_head = true
				break
	# Checking for whether or not crouching input is pressed
	if (down_pressed and is_on_floor()) or would_hit_head:
		is_crouch = true
	return is_crouch

func bounce():
	velocity.y = -600
	return

func activate_powerup():
	if powerup_active:
		return
		
	powerup_active = true
	has_freeze_gun = true
	#sprite_2d.animation = ""
	print("Freeze gun activated")
	
	await get_tree().create_timer(10.0).timeout
	
	deactivate_powerup()
	
func deactivate_powerup():
	powerup_active = false
	has_freeze_gun = false
	has_earned_powerup = false
	#sprite_2d.animation = ""
	
	if game_manager and game_manager.has_method("hide_powerup_icon"):
		game_manager.hide_powerup_icon(player_index)
		
	if game_manager and game_manager.has_method("reset_collectibles"):
		game_manager.reset_collectibles(player_index)
	print("freeze gun deactivated")

func find_enemy_type(enemy) -> String:
	# Getting the enemy script to determine which type of enemy it is
	# ie. Segfault, ProfDemo, or Leek
	var enemy_script = enemy.get_script()
	if enemy_script != null:
		return enemy_script.get_global_name()
	else:
		return ""

func kill_enemy(enemy) -> void:
	# # basic scoring
	# game_manager.add_point(player_index, 50)

	# # bounce + kill
	# bounce()
	# if enemy and enemy.has_method("die"):
	# 	enemy.die()
	# else:
	# 	if enemy:
	# 		enemy.queue_free()

	## Using a helper function to determine the enemy type
	## Then, assigning point values determined from which type of enemy
	var points: int = 0
	# Checking for Segfault enemy
	if find_enemy_type(enemy) == "Segfault":
		points = 5
	# Checking for ProfDemo enemy
	elif find_enemy_type(enemy) == "ProfDemo":
		points = 10
	# Checking for Leek enemy
	elif find_enemy_type(enemy) == "Leek":
		points = 5
	else:
		points = 0
	# Adding the points by calling Game manager
	game_manager.add_point(player_index, points)
	points = 0  # resetting point value for certainty
	
	bounce()  # calling the bounce function after kill
	return


# Helper Methods for extracting Character Selection information
func set_animation(model: StringName) -> void:
	# 1 player logic for now
	# note: implement this with 2 Player logic later?
	print("Called animation method")
	var temp: String = String(model)
	run_anim = "%sRun" % temp
	idle_anim = "%sIdle" % temp
	jump_anim = "%sJump" % temp
	hit_anim = "%sHit" % temp
	slide_anim = "%sSlide" % temp
	crouch_anim = "%sCrouch" % temp

	return
	
func set_character(char_id: String) -> void:
	character_id = char_id
	print("Player character set to: ", character_id)
	#if CHAR_PREFIX.has(char_id):
		#char_prefix = CHAR_PREFIX[char_id]
	#else:
		#push_warning("Unknown character id: %s" % char_id)
		#return
	#_play_current("Idle")

func _play_current(state: String) -> void:
	var anim := "%s%s" % [character_id, state]  # e.g. fantIdle/ chaneyRun
	
	var freeze_anim := "%sFreeze%s" % [character_id, state]
	
	var target := freeze_anim if powerup_active else anim
	
	if sprite_2d.sprite_frames and sprite_2d.sprite_frames.has_animation(target):
		if sprite_2d.animation != target:
			sprite_2d.play(target)
			#if state == "Hit":
				#await sprite_2d.animation_finished 
	elif sprite_2d.sprite_frames and sprite_2d.sprite_frames.has_animation(anim):
		if sprite_2d.animation != anim:
			sprite_2d.play(anim)


func _on_screen_exited() -> void:
	# Example: disable expensive stuff when off-screen
	# set_process(false)
	print("Exited camera frame")
	health = 0
	self.take_damage(3, Vector2.ZERO)
	return
