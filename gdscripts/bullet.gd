extends Area2D

@export var speed := 800.0

var direction: int = 1   # 1 = right, -1 = left

func _physics_process(delta):
	position.x += direction * speed * delta


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	var enemy = area.get_parent()
	if enemy.has_method("die"):
		enemy.call_deferred("die", true)
		queue_free()
		



func _on_body_entered(body: Node2D) -> void:
	if body is TileMapLayer or body.is_class("TileMapLayer"):
		queue_free()
