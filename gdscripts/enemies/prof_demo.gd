class_name ProfDemo

extends Node2D

@export var speed : int
@export var hover_amplitude := 30.0
@export var hover_speed := 4.0
@export var wander_radius := 120.0
@export var change_target_time := 2.0

@onready var sprite = $AnimatedSprite2D
@onready var hit_box: CollisionPolygon2D = $Hit/body
@onready var stomp_head: CollisionShape2D = $Stomp/Head
@onready var stomp_leftwing: CollisionPolygon2D = $Stomp/LeftWing
@onready var stomp_rightwing: CollisionPolygon2D = $Stomp/RightWing

@onready var hit_str: String = "Hit/body"
@onready var stomp_head_str: String = "Stomp/Head"
@onready var stomp_leftwing_str: String = "Stomp/LeftWing"
@onready var stomp_rightwing_str: String = "Stomp/RightWing"

var origin: Vector2
var target_point: Vector2
var time := 0.0
var timer := 0.0

var min_speed: int = 80
var max_speed: int = 160

var dead: bool = false

## Summary:
## 		Acts as the 'Constructor' of ProfDemo enemy type
##
## Description:
##		This method sets the animation to play on instatiation.
##		Also, sets a random speed within a specified range
##
## Parameter:
##		None.
##
## Returns:
##		None.
##
func _ready() -> void:
	sprite.play("default")
	# set random speed
	speed = int(randf_range(min_speed, max_speed))
	return

## Summary:
##		Method that executes during the physics process while the game is running.
##
## Description:
##		This method sets the change 
##
##
##
##
##
## Parameter:
##
##
## Returns:
##
##
func _process(delta):	
	time += delta
	timer += delta

	if timer >= change_target_time:
		timer = 0.0
		pick_new_target()

	var hover_y = sin(time * hover_speed) * hover_amplitude
	
	var to_target = target_point - global_position
	
	var velocity := Vector2.ZERO
	if to_target.length() > 4:
		velocity = to_target.normalized() * speed

	global_position += velocity * delta
	global_position.y = origin.y + hover_y

func die(killed_by_player: bool) -> void:
	if dead:
		return
	dead = true

	#Stopping gameplay interactions
	set_process(false)
	
	# disable collision detection
	if has_node(hit_str):
		hit_box.disabled = true
	if has_node(stomp_head_str):
		stomp_head.disabled = true
	if has_node(stomp_leftwing_str):
		stomp_leftwing.disabled = true
	if has_node(stomp_rightwing_str):
		stomp_rightwing.disabled = true
		
	# Checking if the body entered is player or game stage
	if killed_by_player:
		sprite.play("points_death")     #Play death animation with points
	else:
		sprite.play("no_points_death")  #Play death animation without points
	# sleep until the animation finishes playing before freeing melayepm
	await sprite.animation_finished
	
	queue_free()
	return

func pick_new_target():
	target_point = origin + Vector2(
		randf_range(-wander_radius, wander_radius),
		randf_range(-wander_radius, wander_radius)
	)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1, global_position)
	return

func _on_stomp_body_entered(body: Node2D) -> void:
	var killed_by_player := (body is Player)
	if killed_by_player:
		_kill(body)
	
	call_deferred("die", killed_by_player)
	return

func _kill(body: Node2D) -> void:
	if body.has_method("kill_enemy"):
		body.kill_enemy(self)
	return
