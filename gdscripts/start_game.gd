extends Control


@onready var game_manager = %GameManager
@onready var press_start_audio: AudioStreamPlayer = $PressStartAudio
@onready var beep_stream := preload("res://sound/bgm_loop/LOOP_FeelingLucky.wav")
@onready var vo_press_start: AudioStreamPlayer = get_node_or_null("VO_PressStart")

@onready var idle_screen_anim: AnimatedSprite2D = $IdleScreenAnim
@onready var screen_anim: AnimatedSprite2D = $ScreenAnim

@export var real_player: CharacterBody2D 
@export var demo_bot: CharacterBody2D 

func _ready() -> void:
	# Check our global flag: Are we in the demo, or playing for real?
	idle_screen_anim.play("default")
	screen_anim.play("default")
	if Global.is_attract_mode:
		setup_attract_mode()
	else:
		setup_play_mode()

func setup_attract_mode() -> void:
	show()
	
	# Put real player in a coma
	if real_player:
		real_player.hide()
		real_player.process_mode = Node.PROCESS_MODE_DISABLED 
		
	# Wake up the bot
	if demo_bot:
		demo_bot.show()
		demo_bot.set_physics_process(true)
		var bot_cam = demo_bot.get_node_or_null("Camera2D")
		if bot_cam: bot_cam.make_current()

	if press_start_audio:
		press_start_audio.stream = beep_stream
		press_start_audio.play()

func setup_play_mode() -> void:
	# Hide the start screen
	hide()
	set_process_unhandled_input(false)
	
	# Remove the bot so it doesn't chew up the fresh tiles
	if demo_bot:
		demo_bot.queue_free() 
		
	# Wake up the real player on this completely fresh level!
	if real_player:
		real_player.show()
		real_player.process_mode = Node.PROCESS_MODE_INHERIT 
		
		var player_cam = real_player.get_node_or_null("Camera2D")
		if player_cam: player_cam.make_current()

	# Safely trigger character select after all nodes have finished loading
	if game_manager:
		game_manager.call_deferred("show_character_select")

func _unhandled_input(event: InputEvent) -> void:
	#if event.is_pressed():
		#if visible:
			## 1. Claim the input FIRST while the node is still safely in the tree
			#get_viewport().set_input_as_handled()
			#
			## 2. THEN reload the scene and start the game
			#start_game()
	if not visible:
		return

	if event.is_action_pressed("choose_p1"):
		get_viewport().set_input_as_handled()
		Global.start_num_players = 1
		start_game()
		return

	if event.is_action_pressed("choose_p2"):
		get_viewport().set_input_as_handled()
		Global.start_num_players = 2
		start_game()
		return

func start_game():
	# Stop sounds before resetting
	if press_start_audio: press_start_audio.stop()
	if vo_press_start: vo_press_start.stop()
	
	# Flip the switch! Next time the scene loads, it will skip the demo bot.
	Global.is_attract_mode = false
	
	# Nuke the current scene and start it entirely fresh.
	get_tree().reload_current_scene()


'''
extends Control

@onready var game_manager = %GameManager

# This must match your node name under StartGame
@onready var press_start_audio: AudioStreamPlayer = $PressStartAudio

@onready var beep_stream := preload("res://sound/bgm_loop/LOOP_FeelingLucky.wav")
@onready var vo_press_start: AudioStreamPlayer = get_node_or_null("VO_PressStart")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Show start screen on boot
	
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	show()
	#process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
	#Freeze the game once it boots
	get_tree().paused = true
	
	#SOUND STUFF
	# Make audio run while paused
	press_start_audio.process_mode = Node.PROCESS_MODE_ALWAYS
	if vo_press_start:
		vo_press_start.process_mode = Node.PROCESS_MODE_ALWAYS

	# Assign the stream and start playing
	press_start_audio.stream = beep_stream
	press_start_audio.play()

		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed():
		start_game()
		game_manager.show_character_select()
		get_viewport().set_input_as_handled()
		
func start_game():
	hide()
	#game_manager.show_character_select()
	#Stop listening
	set_process_unhandled_input(false)
	
	#game_manager.show_character_select()
	
	#Unpause game
	#get_tree().paused = false\

	#sound stuff
	# Stop start screen audio
	if press_start_audio: press_start_audio.stop()
	if vo_press_start: vo_press_start.stop()

	hide()
	set_process_unhandled_input(false)
	get_tree().paused = false
'''
