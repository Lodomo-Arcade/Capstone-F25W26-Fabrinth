class_name TrashCan

extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: CollisionPolygon2D = $Hit/CollisionPolygon2D
@onready var stompbox: CollisionShape2D = $Stomp/CollisionShape2D

var triggered: bool

func _ready():
	triggered = false
	sprite.stop()
	sprite.frame = 0
	sprite.animation_finished.connect(_on_animation_finished)

func _on_animation_finished():
	set_process(false)
	$Hit.monitoring = false

func _on_stomp_body_entered(body: Node2D) -> void:
	if triggered:
		return
	else:
		sprite.play()
		if body.has_method("bounce"):
			body.bounce()
		triggered = true
	return

func _on_hit_body_entered(body: Node2D) -> void:
	if triggered:
		return
	else:
		sprite.play()
		if body.has_method("take_damage"):
			body.take_damage(1, global_position)
		triggered = true
	return
