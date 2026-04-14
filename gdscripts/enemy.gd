extends Node2D

const SPEED = 60

var direction = 1

@onready var ray_right = $RayCastRight
@onready var ray_left = $RayCastLeft
@onready var down_right = $RayCastDownRight
@onready var down_left = $RayCastDownLeft
@onready var sprite = $AnimatedSprite2D

func _process(delta):
	# Check platform edge (no floor)
	if not down_right.is_colliding() and direction == 1:
		direction = -1
		sprite.flip_h = true

	elif not down_left.is_colliding() and direction == -1:
		direction = 1
		sprite.flip_h = false

	# Move enemy
	position.x += direction * SPEED * delta

func die():
	queue_free()

func _on_stomp_body_entered(body: Node2D) -> void:
	if body.has_method("kill_enemy"):
		body.kill_enemy(self)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage()	
