# game_over.gd
# Manages the Game Over screen, including score display, initials entry, 
# auto-submit countdown, and saving the score to the leaderboard.

extends Control

@onready var game_manager = %GameManager
@onready var score_label: Label = $ScoreLabel
@onready var initials_selector = $InitialsSelector
@onready var timer_label: Label = get_node_or_null("TimerLabel")

# Preload the arcade font so it's ready before the scene starts
var initial_font = preload("res://fonts/arcade_font.ttf")

#Variables
var final_score: int = 0
var auto_submit_timer: float = 25.0  
var timer_active: bool = false
var time_remaining: float = 0.0


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Making sure no mouse shows
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	#Font
	score_label.add_theme_font_override("font", initial_font)
	# joystick navigation
	await get_tree().process_frame
	#restart_button.grab_focus()
	
	initials_selector.connect("initials_confirmed",  Callable(self, "_on_confirm_pressed"))

# --- Game Over Toggle ---
# Called by GameManager when the game over state changes
func _on_game_manager_toggle_game_over(game_over: bool) -> void:
	if (game_over):
		show()
		await get_tree().process_frame
		#restart_button.grab_focus()
	else:
		pass

# --- Countdown Timer ---
# Runs every frame while the game over screen is visible and timer is activee
func _process(delta: float) -> void:
	if timer_active and is_visible():
		time_remaining -= delta #Countdown
		
		#Update timer display
		if timer_label:
			timer_label.text = "Auto-Submit in: %d" % int(ceil(time_remaining))
		else:
			score_label.text = "Score: %d (Auto-submit in %d)" % [final_score, int(ceil(time_remaining))]
		
		#Auto submit if no time
		if time_remaining <= 0:
			timer_active = false
			set_process(false)
			print("Timer expired, auto-submitting as AAA")
			_on_confirm_pressed("AAA")

# --- Show Game Over ---
# Called externally with the player's final score
func show_game_over(score: int) -> void:
	final_score = score
	score_label.text = "Score: %d" % score
	show()
	
	await get_tree().process_frame
	
	initials_selector.locked = false
	initials_selector.current_pos = 0
	initials_selector.update_display()
	initials_selector.grab_focus()
	
	# Start the auto-submit timer
	time_remaining = auto_submit_timer
	timer_active = true
	set_process(true)  # Enable _process function

#func _on_game_manager_toggle_game_over(game_over: bool) -> void:
	#if(game_over):
		#show_game_over(game_manager.points)
	#else:
		#pass
	


#Function to save score when pressing "accept" or enter key
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and is_visible():
		print("UI Accept pressed, current_pos:", initials_selector.current_pos)
		if initials_selector.current_pos == 3:
			print("Calling _on_confirm_pressed from _input")
			timer_active = false
			set_process(false)
			_on_confirm_pressed(initials_selector.get_initials())


#Save score to a local file for now
func save_score(initials: String, score: int) -> void:
	var file_path = "user://leaderboard.txt"
	
	initials = initials.replace(",", "").strip_edges()
	
	var file = FileAccess.open(file_path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(file_path, FileAccess.WRITE)
	
	file.seek_end()
	file.store_string("%s,%d\n" % [initials, score])
	file.close()

#Save button pressed "accept"/enter
func _on_confirm_pressed(initials: String) -> void:
	timer_active = false
	set_process(false)
	
	print("Confirm pressed, saving score...")
	save_score(initials, final_score)
	initials_selector.locked = true
	
	print("Starting transition to leaderboard...")
	
	# Unpause FIRST so the timer can work
	if get_tree():
		get_tree().paused = false
	
	# Brief delay for feedback
	await get_tree().create_timer(0.5).timeout
	
	print("Displaying leaderboard...")
	
	var leaderboard = get_node("/root/main/UI/Leaderboard")
	leaderboard.show_leaderboard_screen()
	'''
	# Change scene
	if get_tree():
		get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")
	else:
		print("ERROR: Tree is null!")
'''
	
func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_save_button_pressed() -> void:
	pass # Replace with function body.
	
func _on_initials_confirmed(initials: String) -> void:
	save_score(initials, final_score)

	# Show leaderboard, move to menu
	await get_tree().process_frame
	$MenuBar/Restart.grab_focus()
	
func play_gameover_music() -> void:
	
	return
	
func stop_gameover_music() -> void:
	return
