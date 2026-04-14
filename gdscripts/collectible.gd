extends Area2D

# It's necessary to go up 3 levels because apparently scripts can only access
# unique scene objects for the scene they're originally from so instead this
# does it from the perspective of the "SceneObjects" node while in the looping
# scene. Also just so happens to work with the old setup which is a nice bonus
@onready var game_manager: Node = get_node("../../../%GameManager")

func _on_body_entered(body: Node2D) -> void:
	#if (body.name == "CharacterBody2D"):
		#queue_free()
		## below issue is solved, just keeping this here in case something
		## goes horribly wrong
		## #this is just a temp fix to get it to not crash while
		## #I figure out why %GameManager isn't working
		#if game_manager != null:
			#game_manager.add_point(10)
			
	if body is Player:
		queue_free()
		if game_manager != null:
			game_manager.add_point(body.player_index, 10)
