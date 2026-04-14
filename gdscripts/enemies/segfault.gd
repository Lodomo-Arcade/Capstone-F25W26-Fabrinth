## [b]segfault.gd[/b] 
## This handles the movement logic and player interaction
## For the Segfault enemy type.

class_name Segfault

extends Node2D

var speed: int
var min_speed = 60
var max_speed = 180
var direction = 1

var dead: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_right: RayCast2D = $RayCastRight
@onready var ray_left: RayCast2D = $RayCastLeft
@onready var down_right: RayCast2D = $RayCastDownRight
@onready var down_left: RayCast2D = $RayCastDownLeft

@onready var hit_box: CollisionPolygon2D = $Hit/CollisionPolygon2D
@onready var stomp_box: CollisionShape2D = $Stomp/CollisionShape2D
@onready var hit_str: String = "Hit/CollisionPolygon2D"
@onready var stomp_str: String = "Stomp/CollisionShape2D"

@onready var up_right: RayCast2D = $Stomp/UpRight
@onready var up_left: RayCast2D = $Stomp/UpLeft
@onready var up_top: RayCast2D = $Stomp/UpTop

var hitbox_rays := [up_left, up_right, up_top]

## Summary:
## 		Acts as segfault.tscn 'Constructor'
##
## Detailed Behavior:
## 		This method is called when the game starts.
## 		Sets animation to play for each Segfault enemy type.
## 		Sets a random speed this enemy type will move along the game stage
##
## Parameters:
## 		None.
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
## 		Executes the enemy interaction behavior when the game is running
##		
## Detailed Behavior:
## 		Moves along game stage wherever they are instantiated.
## 		Each conditional statement is detecting platform edges 
## 		where they are placed. So that, they don't just fall
##		onto the floor.
##   
## Parameters: 
## 		- delta: time elapsed in seconds since the last method call
##			
## Returns:
##		None.
## 
func _process(delta):
	if dead:
		return
	
	#sprite.play()
	# Check platform edge (no floor)
	if not down_right.is_colliding() and direction == 1:
		direction = -1
		#sprite.flip_h = true
	
	elif not down_left.is_colliding() and direction == -1:
		direction = 1
		sprite.flip_h = false
	
	# Check wall collision
	if ray_right.is_colliding() and direction == 1:
		direction = -1
		#sprite.flip_h = true
	
	elif ray_left.is_colliding() and direction == -1:
		direction = 1
		sprite.flip_h = false
	
	# Move enemy
	#position.x += direction * SPEED * delta
	position.x += direction * speed * delta
	return

## Summary:
##		Executes the Death Logic when the 'Segfault' enemy is killed.
##
## Description:
##		This method is called when the 'kill' stomp box is hit.
##		The method checks through the parameter passed when the method is called
##		to determine if the enemy was killed by the player or the game environment.
## 		On death, this method disables the _process logic and hitboxes.
## 		If this 'Segfault' instance was killed by a player, the funtion invokes
## 		the death animation where the points are displayed.
## 		If not, a regular death animation where there are no points displayed
## 
## Parameters:
## 		- killed_by_player (bool): flag that is raised if this enemy type was 'killed'
## 									by the player.
## 
## Returns:
##		- None

# This die() is part of physics frame. need the call_deferred
func die(killed_by_player: bool) -> void:
	if dead:
		return
	dead = true
	#Stopping gameplay interactions
	set_process(false)
	
	# disable collision detection
	if has_node(hit_str):
		hit_box.disabled = true
	if has_node(stomp_str):
		stomp_box.disabled = true

	# Play death animation
	if killed_by_player:
		sprite.play("points_death")
	else:
		sprite.play("no_points_death")
	# sprite.play("death")
	await sprite.animation_finished
	
	queue_free()
	return

## Summary:
##		Connected method that is invoked when Player or GameStage interacts with
##		the Stomp CollisionShape in 'Segfault.tscn'
##		
## Description:
##		Once either the Player or GameStage 'enters' the CollisionShape,
##		it will execute the 'kill' functionality for this enemy type.
##		This method also contains conditional statements for specific
##		RayCast2D Nodes for better hit detection.
##
##	Parameter:
##		body: This Node should be the object the Segfault enemy type collided with
##				during the physics process
##
##	Returns:
##		None.
##
func _on_stomp_body_entered(body: Node2D) -> void:	
	var killed_by_player := (body is Player)

	# Precursor hit detection ray cast to prevent hitboxes overlapping
	# during player interaction	
	if up_left.is_colliding() or up_top.is_colliding() or up_right.is_colliding():
		_kill(body)
	elif killed_by_player:
		_kill(body)
	else:  # Player still collided so invoke kill function
		_kill(body)	

	call_deferred("die", killed_by_player)

	return

## Summary:
##		Method that invokes the kill_enemy function with whichever object node
##		Segfault collided with.
## 
## Description:
##		When the Segfault enemy type collided with an object during 
##		the physics frame, this function invokes the 'clean up' process
## 		to resolve the gameplay interaction.
##
## Parameter:
##		body: This is the object node that is passed when Segfault collided with.
## 
## Returns:
## 		None.
##
func _kill(body: Node2D) -> void:
	if body.has_method("kill_enemy"):
		body.kill_enemy(self)
	return

## Summary:
## 		Method that invoke the take_damage method with whichever object node
##		Segfault collided with.
##
## Description:
##		When the Segfault enemy type collided with an object during the
##		physics frame, this method invokes the 'Damaging' interactions
##		throughout the gameplay loop.
##
## Parameter:
##		body: This is the object node that is passed when Segfault collided with.
##
## Returns:
##		None.
##
func _on_hit_body_entered(body: Node2D) -> void:
	# need a check to see if the stomp hitbox has been entered
	if body.has_method("take_damage"):
		body.take_damage()	
	return
