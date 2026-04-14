extends Control

@export var accept_action: StringName = &"ui_accept"
@export var screen_player: int = 1  # 1 = this screen emits p1_chosen, 2 = emits p2_chosen
#@onready var select_audio: AudioStreamPlayer = $SelectAudio
@onready var select_audio: AudioStreamPlayer = get_node_or_null("/root/main/UI/CharacterSelect/SelectAudio")
@onready var select_loop_stream: AudioStream = preload("res://sound/bgm_loop/LOOP_CheckThisOut-CharacterSelect.wav")
#@onready var select_vo_stream: AudioStream = preload("res://sound/ui/character_select_open.wav")
@onready var vo_select_open: AudioStreamPlayer = get_node_or_null("VO_SelectOpen")
signal p1_chosen(model: String)
signal p2_chosen(model: String)


var num_players: int = 1
var selecting_player: int = 1  # 1 then 2
var input_locked := false

@onready var buttons: Array[Button] = [
	$UI/ClickLayer/neutral,
	$UI/ClickLayer/bruce,
	$UI/ClickLayer/barb,
	$UI/ClickLayer/kevin,
	$UI/ClickLayer/jesse,
	$UI/ClickLayer/karla,
	$UI/ClickLayer/lorenzo,
]

@onready var sprites: Array[AnimatedSprite2D] = [
	$CharacterCards/NeutralAnimation,
	$CharacterCards/BruceAnimation,
	$CharacterCards/BarbAnimation,
	$CharacterCards/KevinAnimation,
	$CharacterCards/JesseAnimation,
	$CharacterCards/KarlaAnimation,
	$CharacterCards/LorenzoAnimation,
]

@onready var voicelines: Array[AudioStreamPlayer] = [
	$bruce_audio,
	$barb_audio,
	$kevin_audio,
	$jesse_audio,
	$karla_audio,
	$lorenzo_audio,
]

## Used to store default ui inputs
var inputs = [null, null, null, null]
## directional input suffixes, used for ui input handling
var input_names = ["_up", "_down", "_left", "_right"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	#process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	#brian changed the above to work with the global variable tehehe
	hide()
	$UI.hide()

	_fit_all()
	get_viewport().size_changed.connect(_fit_all)
	# Make buttons focusable + connect events by index
	for i in buttons.size():
		var b := buttons[i]
		b.focus_mode = Control.FOCUS_ALL
		b.focus_entered.connect(func():
			print("FOCUS ->", i, buttons[i].name) #debugger
			_show_card(i)
		)
		b.pressed.connect(func():
			print("PRESSED ->", i, buttons[i].name) #debugger
			_pick(i)
		)
	_hide_all_cards()

func open(players: int = 1) -> void:
	if input_locked:
		return
	# Call this from GameManager / main
	#brian trying to change
	# this should freeze the actual real player game so we can use the controller
	#on the actual character select
	get_tree().paused = true
	
	# This code handles making each player control the cursor on the character select
	for i in range(input_names.size()):
		# Store all the default ui inputs in "inputs" so they can be put back later
		inputs[i] = InputMap.action_get_events("ui"+input_names[i])
		# Erase all the events
		InputMap.action_erase_events("ui"+input_names[i])
		# Copy all the events from the current player's in game directional inputs
		for input in InputMap.action_get_events(("p%d" % screen_player)+input_names[i]):
			InputMap.action_add_event("ui"+input_names[i], input)
	
	num_players = players
	selecting_player = 1
	
	show()
	#sound
	# play_char_select.emit(true)
	# sound: do NOT restart if already playing
	# if select_audio:
	# 	select_audio.process_mode = Node.PROCESS_MODE_ALWAYS
	# 	# Set stream if needed
	# 	if select_audio.stream != select_loop_stream:
	# 		select_audio.stream = select_loop_stream

	# 	# Only start if not already playing
	# 	if not select_audio.playing:
	# 		select_audio.play()
	
	## This bit of code kept restarting the sound during player2 selecting
	# make sure audio works even if paused
	#select_audio.process_mode = Node.PROCESS_MODE_ALWAYS
#
	## assign the stream (or skip this line if you already set Stream in Inspector)
	#select_audio.stream = select_loop_stream
#
	#select_audio.stop()
	#select_audio.play()

	$UI.show()
	_hide_all_cards()
	_show_card(0)
	#previously working before brian -> buttons[0].grab_focus()
	
	#new brian change smile
	# 4. Wait exactly one frame for Godot's UI layout math to finish
	await get_tree().process_frame
	# 5. NOW safely grab the focus
	buttons[0].grab_focus()
	# Print to the console to prove we successfully captured the keyboard
	print("Godot Focus is successfully on: ", get_viewport().gui_get_focus_owner())

func close() -> void:
	#another brian change, same as open but opposite
	get_tree().paused = false
	#sound
	if select_audio:
		select_audio.stop()
	hide()
	$UI.hide()
	_hide_all_cards()
	#selected.emit(true)
	
	# This code puts all the default ui inputs back
	for i in range(input_names.size()):
		# Erase all the events
		InputMap.action_erase_events("ui"+input_names[i])
		# Copy all the events from "inputs" back into their respective places
		for input in inputs[i]:
			InputMap.action_add_event("ui"+input_names[i], input)
	

func _hide_all_cards() -> void:
	for s in sprites:
		s.stop()
		s.hide()

func _show_card(i: int) -> void:
	if input_locked:
		return
	_hide_all_cards()

	var s := sprites[i]
	s.show()

	# assumes animations named p1_bruce, p1_barb, etc
	# Use p1_ or p2_ depending on who is selecting right now
	var prefix := "p%d_" % selecting_player
	var anim := prefix + String(buttons[i].name)

	if s.sprite_frames and s.sprite_frames.has_animation(anim):
		s.play(anim)
	else:
		# fallback: if p2_* animation doesn't exist, try p1_*
		var fallback := "p1_" + String(buttons[i].name)
		if s.sprite_frames and s.sprite_frames.has_animation(fallback):
			s.play(fallback)
		else:
			# nothing found - show card but don't crash
			s.stop()

	
	sprites[i].visible = true
	sprites[i].z_index = 100
	sprites[i].position = get_viewport().get_visible_rect().size * 0.5


func _pick(i: int) -> void:
	if i == 0:
		return # don't allow neutral selection
	#p1_chosen.emit(String(buttons[i].name))
	# don't hide here; let GameManager decide what to do next
	var model := String(buttons[i].name)

	if selecting_player == 1:
		## Do I add the voiceline here?

		## input locking while animation is playing
		input_locked = true
		# get_tree().paused = true
		voicelines[i - 1].play()
		await voicelines[i - 1].finished
		# get_tree().paused = false
		# while (not voicelines[i - 1].finished):
			# get_viewport().set_input_as_handled()
		# await voicelines[i - 1].finished
		# _play_voiceline(i)
		# INSERT HELPER FUNCTION FOR VOICELINE
		input_locked = false

		p1_chosen.emit(model)

		if num_players == 2:
			selecting_player = 2
		else:
			p2_chosen.emit(model)

		# in 1P mode, GameManager will close/unpause
	#else:
		#p2_chosen.emit(model)
		# GameManager will close/unpause
func _play_voiceline(i: int):
	if input_locked:
		return
	input_locked = true
	voicelines[i - 1].play()
	await voicelines[i - 1].finished
	input_locked = false
	return

func focus_first_button() -> void:
	if buttons.size() > 0:
		buttons[0].grab_focus()
		
		
func _unhandled_input(event: InputEvent) -> void:
	if input_locked:
		get_viewport().set_input_as_handled()
		return
	
	if event.is_action_pressed(accept_action):
		var f := get_viewport().gui_get_focus_owner()
		if f is Button:
			var idx := buttons.find(f)
			if idx != -1:
				print("ACCEPT ->", idx, buttons[idx].name)
				_pick(idx)
		get_viewport().set_input_as_handled()

func _fit_all() -> void:
	for s in sprites:
		_stretch_sprite_to_screen(s)


func _stretch_sprite_to_screen(s: AnimatedSprite2D) -> void:
	var view_size := get_viewport().get_visible_rect().size
	# using the current animation
	#var anim := s.animation
	var frames := s.sprite_frames
	#if anim == "" or frames == null or !frames.has_animation(anim):
		#return
	if frames == null:
		return
	var anims := frames.get_animation_names()
	if anims.is_empty():
		return
	var anim := anims[0]  # use first available animation for sizing
	var tex := frames.get_frame_texture(anim, 0)
	if tex == null:
		return
		
	var tex_size := tex.get_size()
	
	s.centered = true
	s.position = view_size * 0.5
	s.scale = Vector2(view_size.x / tex_size.x, 
					  view_size.y / tex_size.y)




#-------------------------------------------------------------------------------
#extends Control
#
#enum Phase { NULL, P1_ONLY, P1_SELECT, P2_SELECT, DONE }
#
#@onready var game_manager = %GameManager
#
##@export var character: PackedScene
##@onready var game_manager = %GameManager
#
## Array of "invisible" buttons to trigger card switching
#@onready var buttons: Array[Button] = [
	#$UI/ClickLayer/neutral,
	#$UI/ClickLayer/bruce,
	#$UI/ClickLayer/barb,
	#$UI/ClickLayer/kevin,
	#$UI/ClickLayer/jesse,
	#$UI/ClickLayer/karla,
	#$UI/ClickLayer/lorenzo,
#]
#
#@onready var sprites: Array[AnimatedSprite2D] = [
	#$CharacterCards/NeutralAnimation,
	#$CharacterCards/BruceAnimation,
	#$CharacterCards/BarbAnimation,
	#$CharacterCards/KevinAnimation,
	#$CharacterCards/JesseAnimation,
	#$CharacterCards/KarlaAnimation,
	#$CharacterCards/LorenzoAnimation
#]
#
#var phase: Phase = Phase.NULL
##var p1_model: StringName  # holds model selection to be exported
##var p2_model: StringName  # holds model selection to be exported
#
#signal p1_chosen(p1_model: String)
##signal p2_chosen(p2_model: String)
#
## note: once the DONE flag is pressed, needs to move scenes or hide this in the UI
## note: This is the logic for two people
## note: i still need to make sure that P2 cannot input while P1 is selecting and visa versa
## note: still need to work out how to pass the information from selection to main_character
##	   so that it plays the correct animation.
 #
#
#func _ready() -> void:
	##print("CharacterSelect READY", get_path(), "paused=", get_tree().paused)
	### Listening for input while the scene tree is still paused.
	#process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	###show()
	#visible = true
	#show()
	#$UI.visible = true
	#$UI.show()
	#### Grabbing screensize and stretching animation cards to it
	###_fit_all()
	###get_viewport().size_changed.connect(_fit_all)
	####show()
	#### Engage the P1_SELECT phase
	####phase = Phase.P1_SELECT   # USED THIS FOR DEBUGGING between states
	#phase = Phase.P1_ONLY		# USED FOR DEBUGGING FOR P1_ONLY
	###
	#### Begin with Neutral Character Card.
	###buttons[0].grab_focus()  # triggers _on_neutral_focus_entered() signal
	#for b in buttons:
		#b.focus_mode = Control.FOCUS_ALL
	##hide all cards initially
#
	###stretch/center
	##_fit_all()
	##get_viewport().size_changed.connect(_fit_all)
	##
	###start on neutral so focus_entered fires and the first card appears
	##get_viewport().gui_release_focus()
	#buttons[0].grab_focus()
	##
	##	--- ----------------------- BRUTE FORCE SHOW ---------------------------
	##process_mode = Node.PROCESS_MODE_ALWAYS  
	##show()
##
	##var s := $CharacterCards/NeutralAnimation
	##print("NeutralAnimation class=", s.get_class(),
		##" visible=", s.visible,
		##" pos=", s.global_position,
		##" z=", s.z_index,
		##" frames=", s.sprite_frames)
##
	##s.visible = true
	##s.modulate.a = 1.0
	##s.global_position = Vector2(200, 200)
	##s.z_index = 9999
	##s.play("p1_neutral")
##-------------------------------------------------------------------------------

#
#
## Neutral selection screen
#func _on_neutral_focus_entered() -> void:
	#sprites[0].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[0].play("p1_neutral")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[0].play("p2_neutral")
#
	#sprites[0].show()  # Needs to show AFTER selection as been made
	#return
#
#func _on_neutral_focus_exited() -> void:
	#sprites[0].stop()
	#sprites[0].hide()
	#return
#
#func _on_neutral_pressed() -> void:
	#pass # you shouldn't be able to select the Unselected Character
#
#
## Bruce's Character selection buttons
#func _on_bruce_focus_entered() -> void:
	#sprites[1].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[1].play("p1_bruce")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[1].play("p2_bruce")
	#
	#sprites[1].show()  # Needs to show AFTER selection as been made
	#return
#
#func _on_bruce_focus_exited() -> void:
	#sprites[1].hide()
	#sprites[1].stop()
#
#func _on_bruce_pressed() -> void:
	#if phase == Phase.P1_ONLY:
		##p1_model = buttons[1].name
		#p1_chosen.emit(String(buttons[1].name))
		## EMIT The signal HERE!!!
		## Call the method connection
		#phase = Phase.DONE
		#return
	#if phase == Phase.P1_SELECT:
		##p1_model = buttons[1].name
		##p1_chosen.emit(String(buttons[1].name))
		#phase = Phase.P2_SELECT
		#buttons[0].grab_focus()
	#elif phase == Phase.P2_SELECT:
		##p2_model = buttons[1].name
		##p2_chosen.emit(buttons[1].name)
		#phase = Phase.DONE
	#return
#
## Barbara's character selection buttons
#func _on_barb_focus_entered() -> void:
	#sprites[2].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[2].play("p1_barb")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[2].play("p2_barb")
	#
	#sprites[2].show()
	#return
#
#func _on_barb_focus_exited() -> void:
	#sprites[2].hide()
	#sprites[2].stop()
	#return
#
#func _on_barb_pressed() -> void:
	#if phase == Phase.P1_ONLY:
		##p1_model = buttons[2].name
		#phase = Phase.DONE
		#return
	#if phase == Phase.P1_SELECT:
		##p1_model = buttons[2].name
		#phase = Phase.P2_SELECT
		#buttons[0].grab_focus()
	#elif phase == Phase.P2_SELECT:
		##p2_model = buttons[2].name
		#phase = Phase.DONE
	#return
#
#
## Kevin's Charcater selction buttons
#func _on_kevin_focus_entered() -> void:
	#sprites[3].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[3].play("p1_kevin")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[3].play("p2_kevin")
		#
	#sprites[3].show()
	#return
#
#func _on_kevin_focus_exited() -> void:
	#sprites[3].stop()
	#sprites[3].hide()
	#return
#
#func _on_kevin_pressed() -> void:
	#if phase == Phase.P1_ONLY:
		##p1_model = buttons[1].name
		#phase = Phase.DONE
		#return
	#if phase == Phase.P1_SELECT:
		##p1_model = buttons[3].name
		#phase = Phase.P2_SELECT
		#buttons[0].grab_focus()
	#elif phase == Phase.P2_SELECT:
		##p2_model = buttons[3].name
		#phase = Phase.DONE
	#return
#
#
## Jesse's character selection buttons
#func _on_jesse_focus_entered() -> void:
	#sprites[4].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[4].play("p1_jesse")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[4].play("p2_jesse")
	#
	#sprites[4].show()
	#return
#
#func _on_jesse_focus_exited() -> void:
	#sprites[4].stop()
	#sprites[4].hide()
	#return
#
#func _on_jesse_pressed() -> void:
	#if phase == Phase.P1_ONLY:
		##p1_model = buttons[1].name
		#phase = Phase.DONE
		#return
	#if phase == Phase.P1_SELECT:
		##p1_model = buttons[4].name
		#phase = Phase.P2_SELECT
		#buttons[0].grab_focus()
	#elif phase == Phase.P2_SELECT:
		##p2_model = buttons[4].name
		#phase = Phase.DONE
	#return
#
#
## Karla's character selction buttons
#func _on_karla_focus_entered() -> void:
	#sprites[5].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[5].play("p1_karla")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[5].play("p2_karla")
		#
	#sprites[5].show()
	#return
#
#func _on_karla_focus_exited() -> void:
	#sprites[5].stop()
	#sprites[5].hide()
	#return
#
#func _on_karla_pressed() -> void:
	#if phase == Phase.P1_ONLY:
		##p1_model = buttons[1].name
		#phase = Phase.DONE
		#return
	#if phase == Phase.P1_SELECT:
		##p1_model = buttons[5].name
		#phase = Phase.P2_SELECT
		#buttons[0].grab_focus()
	#elif phase == Phase.P2_SELECT:
		##p2_model = buttons[5].name
		#phase = Phase.DONE
	#return
#
#
## Lorenzo's Character selection buttons
#func _on_lorenzo_focus_entered() -> void:
	#sprites[6].frame = 0
	## Player 1 Character Selection Animation Display
	#if phase == Phase.P1_SELECT or phase == Phase.P1_ONLY:
		#sprites[6].play("p1_lorenzo")
	## Player 2 Character Selection Animation Display
	#elif phase == Phase.P2_SELECT:
		#sprites[6].play("p2_lorenzo")
	#
	#sprites[6].show()
	#return
	#
#func _on_lorenzo_focus_exited() -> void:
	#sprites[6].stop()
	#sprites[6].hide()
	#return
#
#func _on_lorenzo_pressed() -> void:
	#if phase == Phase.P1_ONLY:
		##p1_model = buttons[1].name
		#phase = Phase.DONE
		#return
	#if phase == Phase.P1_SELECT:
		##p1_model = buttons[6].name
		#phase = Phase.P2_SELECT
		#buttons[0].grab_focus()
	#elif phase == Phase.P2_SELECT:
		##p2_model = buttons[6].name
		#phase = Phase.DONE
	#return
#
#func _on_p_1_chosen(p1_model: String) -> void:
	## call the Player class_name
	##var player : Player = $Player
	##var player: Player = get_parent().get_node("Player")
	##player.set_animation(p1_model)
	#game_manager.on_character_chosen(p1_model)
