extends Sprite2D

## Whether or not the tile has a floor
var has_floor = true

var backgrounds := [
	preload("res://assets/gamestage/backdrop/new/hallwayBlank.png"),
	preload("res://assets/gamestage/backdrop/new/hallwayArrows.png"),
	preload("res://assets/gamestage/backdrop/new/hallwayEPL.png"),
	preload("res://assets/gamestage/backdrop/new/stairsBG.png"),
]

func _ready() -> void:
	texture = backgrounds.pick_random()
	# This is supposed to disable the floor if has_floor is false but it doens't
	# work
	if not has_floor:
		get_node("Floor").set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
