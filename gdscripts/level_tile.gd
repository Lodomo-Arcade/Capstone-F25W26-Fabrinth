extends Node2D

#@onready var music: AudioStreamPlayer = get_node("/root/main/GameplayAudio")
#
#@onready var track_normal: AudioStream = preload("res://sound/bgm_loop/LOOP_MysteriousCave.wav")
#@onready var loop_stream := preload("res://sound/bgm_loop/LOOP_Up for the Challenge.wav")
###@onready var vo_gameplay: AudioStreamPlayer = get_node_or_null("VO_Gameplay)


## Stores the previous tile so that it can be deleted later to avoid memory
## consumtion
var previous
## Preloaded level_tile scene so it can be instantiated
var level_tile = preload("res://scenes/level_tile.tscn")
## Controlls how far away to spawn the next tile, should always match the actual
## width of the tiles. Defaults to 980
@export var width = 980
## Preloaded array of layout scenes
var layouts := [
	#preload("res://scenes/layouts/Layout0.tscn"), # blank tile
	preload("res://scenes/layouts/Layout1.tscn"),
	preload("res://scenes/layouts/Layout2.tscn"),
	preload("res://scenes/layouts/Layout3.tscn"),
	preload("res://scenes/layouts/Layout4.tscn"),
	preload("res://scenes/layouts/Layout5.tscn"),
	preload("res://scenes/layouts/Layout6.tscn"), # requires sliding
	preload("res://scenes/layouts/Layout7.tscn"),
	preload("res://scenes/layouts/Layout8.tscn"),
	preload("res://scenes/layouts/Layout9.tscn"), # requires sliding
	preload("res://scenes/layouts/Layout10.tscn"),
	preload("res://scenes/layouts/Layout11.tscn"),
	preload("res://scenes/layouts/Layout12.tscn"), # requires sliding
	preload("res://scenes/layouts/Layout13.tscn"), # requires sliding
	preload("res://scenes/layouts/Layout14.tscn"),
	preload("res://scenes/layouts/Layout15.tscn"),
	preload("res://scenes/layouts/Layout16.tscn"),
	preload("res://scenes/layouts/Layout17.tscn"),
	preload("res://scenes/layouts/Layout18.tscn"), # requires sliding, add leek enemy to center later
	preload("res://scenes/layouts/Layout19.tscn"),
	preload("res://scenes/layouts/Layout20.tscn"), # maybe add leek to top of locker
]

func _ready() -> void:
	# This is supposed to make it so that there can be a chance for a tile
	# with no floors, it doesn't currently work though
	get_node("TileBackground").has_floor = true
	# Tile moves itself to index 0 so that the player draws on top of it
	get_parent().move_child.call_deferred(self, 0)
	# Pick a random layout, instantate it and then child it to this object so
	# it can easily be deleted later
	var layout = layouts.pick_random().instantiate()
	add_child(layout)


## Runs whenever a physics body enters the "Trigger" node's area
func _on_trigger_body_entered(body: Node2D) -> void:
	# Only run the code if the body that entered the area is the player
	if body is Player:
		# Instantiate a new tile, move to the right by the width variable,
		# set it's previous value to this node, set the width to the same as
		# this one, then add it as a child to SceneObjects
		var next = level_tile.instantiate()
		next.position = position + Vector2(width, 0)
		next.previous = self
		# This needs to be done since if the value of width is changed in the
		# editor it will only affect the first tile, this cascades it down to
		# future tiles
		next.width = width
		# Need to call add_child deferred since the body_entered signal is sent
		# durring a physics step
		get_parent().call_deferred("add_child", next)
		# Need to make sure these are non-null because otherwise the game would
		# crash
		if previous != null and previous.previous != null:
			# Delete the tile from two areas ago since it can't be seen anymore
			previous.previous.queue_free()
		# Delete the "Trigger" node so the player can't keep spawning tiles
		get_node("Trigger").queue_free()
