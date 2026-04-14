extends Node

@export var game_over_scene_path := "res://game_over.tscn"
@export var leaderboard_scene_path := "res://scenes/leaderboard.tscn"

@onready var points_label: Label = %PointsLabel
@onready var points_label_p2: Label = %PointsLabelP2
@onready var hearts_p1: Node = get_node("/root/main/UI/Hearts")
@onready var hearts_p2: Node = %HeartsP2
@onready var scene_objects: Node = get_node("/root/main/SceneObjects")
@onready var game_over_ui: Control = $"/root/main/UI/GameOver"
#@onready var leaderboard_vbox: VBoxContainer = game_over_ui.get_node("LeaderboardVBox")
#@onready var start_screen: Control = $/root/main/UI/StartGame
@onready var character_select: Control = $"/root/main/UI/CharacterSelect"

@onready var music_manager: Node = $"/root/main/music_manager"

#@onready var character_select := get_tree().current_scene.get_node("UI/CharacterSelect") as Control
#@onready var start_screen := get_tree().current_scene.get_node("UI/StartGame") as Control
#@onready var player := get_tree().current_scene.get_node("SceneObjects/CharacterBody2D")
@onready var player = get_node("/root/main/SceneObjects/CharacterBody2D")

@onready var character_select_p1: Control = $"/root/main/UI/CharacterSelect"
@onready var character_select_p2: Control = $"/root/main/UI/CharacterSelect2"

@onready var player2_panel = $"/root/main/UI/Panel2"
@onready var powerup_ui: TextureRect = $"/root/main/UI/Panel/powerup_ui"
@onready var powerup2_ui: TextureRect = $"/root/main/UI/Panel2/powerup2_ui"
signal toggle_game_paused(is_paused)

var p1_points: int = 0
var p2_points: int = 0

#player doesnt spawn dead
var p1_dead := false
var p2_dead := false


var player2: Player = null
var _game_paused := false
var game_over := false

var p1_collectibles: int = 0
var p2_collectibles: int = 0
const POWERUP_THRESHOLD = 10

#Add a player coutn + setter
@export var num_players: int = 1

func set_num_players(n: int) -> void:
	num_players = clamp(n, 1, 2)


func _ready() -> void:
	#process_mode = Node.PROCESS_MODE_ALWAYS
	#set_process_unhandled_key_input(true)
	#character_select.p1_chosen.connect(_on_character_chosen)
	#get_tree().paused = true --removed because start screen wasnt showing
	#character_select.open() ---removed because start screen wasnt showing
	
	#get_tree().paused = false
	
	#character_select.selected.connect(music_manager.play_music)

	# Connecting CharacterSelect signal to play BGM
	#character_select.play_char_select.connect(%MusicManager.play_character_select_music)


	# hide P2 UI by default (until 2P is chosen)
	set_num_players(Global.start_num_players)
	p1_dead = false #check to make sure player 1 isnt dead
	p2_dead = false #check to make sure player 2 isnt dead

	if num_players < 2:
		player2_panel.hide()
	else:
		player2_panel.show()

	points_label_p2.hide()
	hearts_p2.hide()
	character_select_p1.p1_chosen.connect(_on_character_chosen)
	character_select_p2.p2_chosen.connect(_on_p2_character_chosen)
	#get_tree().paused = true --removed because start screen wasnt showing
	#character_select.open() ---removed because start screen wasnt showing
	# make sure P1 uses correct hearts
	if player and player.has_method("set_hearts"):
		player.player_index = 1
		player.set_hearts(hearts_p1)
		
	powerup_ui.hide()
	powerup2_ui.hide()


func _spawn_player2_if_needed() -> void:
	if player2 != null:
		return

	var p2_scene: PackedScene = preload("res://scenes/main_character.tscn")
	player2 = p2_scene.instantiate() as Player
	player2.name = "CharacterBody2D_P2"
	player2.player_index = 2

	# spawn near P1
	player2.global_position = player.global_position + Vector2(80, 0)

	scene_objects.add_child(player2)
	#player.get_parent().add_child(player2)
	# hook P2 hearts
	if player2.has_method("set_hearts"):
		player2.set_hearts(hearts_p2)

	# ensure P2 UI is visible
	points_label_p2.show()
	hearts_p2.show()



func _on_p2_character_chosen(model: String) -> void:
	print("P2 chosen:", model)

	_spawn_player2_if_needed()
	player2.set_character(model)
	player2.set_hearts(hearts_p2)

	# close/hide P2 selection screen and start
	character_select_p2.close()
	character_select_p2.hide()
	get_tree().paused = false
	music_manager.play_character_select_music(false)
	music_manager.play_gameplay_music(0)
	$"/root/main/SceneObjects/Camera2D".moving = true
	$"/root/main/SceneObjects/Camera2D".process_mode = Node.PROCESS_MODE_INHERIT


# "Menu" key press is mapped to pull up menu
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		game_paused = !game_paused
		get_viewport().set_input_as_handled() # prevents double-handling

'''
# Point scoring
func add_point_distance():
	points += 1
	print(points)
	points_label.text = str(points)
'''

func add_point(player_index: int, amount: int = 1):
	if player_index == 1:
		p1_points += amount
		p1_collectibles += 1
		if p1_collectibles >= POWERUP_THRESHOLD:
			p1_collectibles = 0
			if player and player.has_method("grant_powerup"):
				player.grant_powerup()
	else:
		p2_points += amount
		p2_collectibles += 1
		if p2_collectibles >= POWERUP_THRESHOLD:
			p2_collectibles = 0
			if player2 and player2.has_method("grant_powerup"):
				player2.grant_powerup()

	points_label.text = str(p1_points)
	points_label_p2.text = str(p2_points)
	
func reset_collectibles(player_index: int) -> void:	
	if player_index == 1:
		p1_collectibles = 0
	else:
		p2_collectibles = 0
# This portion of the code listens for "pausing"
var game_paused: bool:
	get: return _game_paused
	set(value):
		_game_paused = value
		get_tree().paused = _game_paused
		toggle_game_paused.emit(_game_paused)


# Methods to handle 'game-state-flow' logic
func trigger_game_over() -> void:
	# Godot's way of avoiding to clear collision entities
	# while physics is running
	call_deferred("_show_game_over")

# Method called from `trigger_game_over()`
# Handles showing gameover screen
func _show_game_over() -> void:
	get_tree().paused = true
	music_manager.play_gameplay_music(-1)
	music_manager.play_leaderboard_music(true)
	$"/root/main/SceneObjects/Camera2D".moving = false
	game_over_ui.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	game_over_ui.show()
	
	await get_tree().process_frame
	
	var final_score = p1_points + p2_points
	
	#Display final score in game over screen
	game_over_ui.call("show_game_over", final_score)
	#show_leaderboard()
	

# Method to transition to leaderboard scene
func show_leaderboard_scene() -> void:
	# Unpause first while we still have access to the tree
	if get_tree():
		get_tree().paused = false
		get_tree().call_deferred("change_scene_to_file", leaderboard_scene_path)


func restart_game():
	game_over = false
	game_paused = false
	get_tree().paused = false
	# implement gameover screen 
	
	# implement input option if the user wants to play again
	p1_dead = false
	p2_dead = false
	get_tree().reload_current_scene() 

#
#func show_character_select() -> void:
	#start_screen.hide()
	#
	#print("CharacterSelect node:", character_select)
	#print("is_inside_tree:", character_select.is_inside_tree())
	#print("visible before:", character_select.visible)
	#
	#character_select.show()
	#
	#print("visible after:", character_select.visible)
	

func show_character_select() -> void:
	##character_select.show() # adjust name to your exact node name
	#start_screen.hide()
	#character_select.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	#character_select.show()
	#character_select.move_to_front()
	#get_tree().paused = true
	music_manager.play_character_select_music(true)
	get_tree().paused = true
	$"/root/main/UI/StartGame".hide()
	character_select_p2.hide()
	character_select_p1.show()
	character_select_p1.open(num_players)
	
func show_character_select_2p():
	if character_select_p2:
		music_manager.play_character_select_music(true)
		character_select_p2.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
		character_select_p2.show()
		
		


func player_died(player_index: int) -> void:
	if player_index == 1:
		p1_dead = true
	else:
		p2_dead = true

	# 1 player: die -> game over
	if num_players == 1:
		trigger_game_over()
		return

	# 2 player: only game over when BOTH are dead
	if p1_dead and p2_dead:
		trigger_game_over()


func _on_character_chosen(model: String) -> void:
	#if player == null:
		#player = get_tree().current_scene.get_node("SceneObjects/CharacterBody2D")
	#player.set_animation(model)
	#character_select.hide()
	## continue game logic here (spawn enemies, start timer, etc.)
	#get_tree().paused = false
	#player.set_character(model)

	# Calling Music Manager
	# music_manager.play_character_select_music(true)

	print("P1 chosen:", model)
	player.set_character(model)
	player.set_hearts(hearts_p1)
	
	# If 2-player mode, DO NOT close yet.
	# CharacterSelect will automatically switch to P2 picking.
	if num_players == 2:
		points_label_p2.show()
		hearts_p2.show()
		#return
		
		# close/hide P1 selection screen
		character_select_p1.close()
		character_select_p1.hide()

		# open P2 selection screen (your separate assets)
		character_select_p2.show()
		character_select_p2.open(1) # only need one pick on this screen
		await get_tree().process_frame
		character_select_p2.focus_first_button()
		# music_manager.play_character_select_music(false)
		# music_manager.play_gameplay_music(0)
	else:	
		# 1-player: close P1 screen and start
		character_select_p1.close()
		character_select_p1.hide()
		get_tree().paused = false
		music_manager.play_character_select_music(false)
		music_manager.play_gameplay_music(0)
		$"/root/main/SceneObjects/Camera2D".moving = true
		$"/root/main/SceneObjects/Camera2D".process_mode = Node.PROCESS_MODE_INHERIT

	# Stopping the Character Select Music
	# music_manager.play_character_select_music
	# music_manager.play_character_select_music(false)
	# music_manager.play_gameplay_music(0)

	return

func show_powerup_icon(player_index: int):
	if player_index == 1:
		powerup_ui.show()
	elif player_index == 2:
		powerup2_ui.show()
		
func hide_powerup_icon(player_index: int):
	if player_index == 1:
		powerup_ui.hide()
	elif player_index == 2:
		powerup2_ui.hide()
