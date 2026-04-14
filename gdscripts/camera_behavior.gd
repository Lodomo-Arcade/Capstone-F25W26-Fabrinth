extends Camera2D

# TODO: once enemies are implemented they need to be put on a different
# collision layer so they don't get pushed along by the wall, the floor
# will need to be set to both the enemy and player's layer.
## Needs a left wall as tall as the stage to prevent the player from
## backtracking. Needs to be an [AnimatableBody2D]
@export var left_wall: AnimatableBody2D

## How far to offset the camera's left edge from the player. Defaullts to 490
#@export var player_offset = 490

@onready var music_manager: Node = $"/root/main/music_manager"

@export var starting_speed = 70.0
var speed_mult = 1
var old_speed_mult = 1
var speed_ramp = 37.5
var moving = false

func _ready() -> void:
	# Set the top and bottom limit, probably don't need to do this since it can
	# be done in the editor but better safe than sorry
	limit_top = 0
	limit_bottom = 0
	limit_left = -582

func _process(delta: float) -> void:
	# Uses the last_bar_x from the player to determine the left limit of the
	# camera, that way even if the player is knocked backward the camera doesn't
	# move left
	#limit_left = get_parent().last_bar_x - player_offset
	if moving:
		speed_mult = min(floor((limit_left + 582) / 4900) + 1, 6)
	if old_speed_mult != speed_mult:
		match speed_mult:
			3:
				music_manager.play_gameplay_music(1)
			5:
				music_manager.play_gameplay_music(2)
			6:
				music_manager.play_gameplay_music(3)
		old_speed_mult = speed_mult
	
	if moving:
		limit_left += floor((starting_speed + (speed_mult * speed_ramp)) * delta)
	
	# Uses the camera's left limit to set the wall's position, that way it
	# always lines up visually with where the user thinks they would be able to
	# walk to
	left_wall.position = Vector2(limit_left, 0)


func _on_kill_area_body_entered(body: Node2D) -> void:
	if body is Player:
		print("ate shit")
		body.take_damage()
		body.position.x = limit_left + 582
		body.position.y = -300
	print("kill area entered")
