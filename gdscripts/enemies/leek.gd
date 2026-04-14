class_name Leek

extends Node2D

var speed: int
var min_speed = 60
var max_speed = 100
var direction = 1

var dead: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var down_left: RayCast2D = $DownLeft
@onready var down_right: RayCast2D = $DownRight
@onready var left: RayCast2D = $Left
@onready var right: RayCast2D = $Right

@onready var hit_box: CollisionShape2D = $Hit/CollisionShape2D
@onready var stomp_box: CollisionPolygon2D = $Stomp/CollisionPolygon2D
@onready var hit_str: String = "Hit/CollisionShape2D"
@onready var stomp_str: String = "Stomp/CollisionPolygon2D"

func _ready() -> void:
	sprite.play("default")    # Play the default animation
	# Set random speed each 'spawn' when tiles are loaded in
	speed = int(randf_range(min_speed, max_speed))
	return

# The Gameplay interaction function (how this moves; attacks; etc)
func _process(delta):
	if dead:
		return
	
	# Check platform edge (no floor)
	if not down_right.is_colliding() and direction == 1:
		direction = -1
		# sprite.flip_h = true
	
	elif not down_left.is_colliding() and direction == -1:
		direction = 1
		# sprite.flip_h = false
	
	# Check wall collision
	if right.is_colliding() and direction == 1:
		direction = -1
		# sprite.flip_h = true
	
	elif left.is_colliding() and direction == -1:
		direction = 1
		# sprite.flip_h = false
	
	# Move enemy
	position.x += direction * speed * delta
	return

# Essentially, a 'destructor' for the enemy
# There are some behaviors that needs to be completed when the PC
# Kills the enemy roaming/patrolling around the game stage
func die(killed_by_player: bool) -> void:
	if dead:
		return
	dead = true

	# Stopping gameplay interactions
	set_process(false)

	# Disabling the hit and stomp collision detection
	if has_node(hit_str):
		hit_box.disabled = true
	if has_node(stomp_str):
		stomp_box.disabled = true

	# Play the death animation
	if killed_by_player:
		sprite.play("points_death")
	else:
		sprite.play("no_points_death")
	#sprite.play("death")
	await sprite.animation_finished
	
	queue_free()
	return

func _on_stomp_body_entered(body: Node2D) -> void:
	var killed_by_player := (body is Player)
	if killed_by_player:
		_kill(body)
	
	# call_deferred to call self.die() for cleanup once enemy is killeddead
	call_deferred("die", killed_by_player)

	return

func _kill(body: Node2D) -> void:
	if body.has_method("kill_enemy"):
		body.kill_enemy(self)
	return

func _on_hit_body_entered(body: Node2D) -> void:
	# need a check to see if the stomp hitbox has been entered
	if body.has_method("take_damage"):
		body.take_damage(1, global_position)	
	return
