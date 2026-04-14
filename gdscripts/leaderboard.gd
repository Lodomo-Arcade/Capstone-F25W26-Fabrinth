# leaderboard.gd
# Displays the top 10 high scores loaded from a local save file.
# Each entry shows rank, initials, and score in a formatted row.
# After a set time the screen automatically returns to the main game scene.

'''
- This script runs when the leaderboard scene loads
- Read scores from leaderboard.txt 
- Stores entries in an array of dictionaries
- Creates rows using HboxContainer and Labels
- Displays only the top 10 scores
- After 20 Seconds returns to idle/main screen

My Process
- First focused on reading and storing the file data/scores
- Then added sorting logic to display it from highest to lowest
- Built leaderboard UI
- Added auto-return timer for smooth looping

Issues/Fixes
-Scores not sorting correctly -> Added manual nested loop sorting
-Leaderboard entries duplicating -> Cleared old children with queue_free()
-Scene not switching back to idle screen -> Added an auto restart timer
- CURRENT ISSUE: Auto restart timer is starting during game
'''

extends Control

@onready var leaderboard_vbox: VBoxContainer = $LeaderboardVBox

# --- Settings ---
var auto_return_time := 15.0 # Seconds before automatically returning to the game
var _return_timer: SceneTreeTimer = null 
var _waiting := false

# --- Font ---
# Preload arcade font to apply to all dynamically created labels
var leaderboard_font = preload("res://fonts/arcade_font.ttf")

# --- Ready ---
# Called once when the scene loads
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	hide() #Hide leaderboard until it's meant to be shown
	

#Functions to start the countdown only when leaderboard is visible
func show_leaderboard_screen() -> void:
	show()
	show_leaderboard() 
	
	start_auto_return_timer()

func start_auto_return_timer() -> void:
	_waiting = true
	_return_timer = get_tree().create_timer(auto_return_time)
	await _return_timer.timeout
	
	# Only run if we weren't interrupted by input
	if _waiting:
		_return_to_game()
	
	# Restart game / go back to idle
	#Global.is_attract_mode = true
	#get_tree().reload_current_scene()

func _input(event: InputEvent) -> void:
		if _waiting and (event is InputEventKey or event is InputEventJoypadButton) and event.pressed:
			_waiting = false
			_return_to_game()
			if get_viewport():
				get_viewport().set_input_as_handled()


# --- Show Leaderboard ---
# Reads scores from the save file, sorts them highest to lowest,
# then builds and displays the top 10 as labeled rows
func show_leaderboard():
	var file_path = "user://leaderboard.txt"
	var scores = []
	
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		while not file.eof_reached():
			var line = file.get_line().strip_edges()
			if line != "":
				var parts = line.split(",")
				if parts.size() == 2:
					var initials = parts[0]
					var score = int(parts[1])
					scores.append({"initials": initials, "score": score})
		file.close()
		
	#Sort scores highest to lowest
	for i in range(scores.size()):
		for j in range(i + 1, scores.size()):
			if scores[j]["score"] > scores[i]["score"]:
				var tmp = scores[i]
				scores[i] = scores[j]
				scores[j] = tmp
	
	#Clear old labels
	for child in leaderboard_vbox.get_children():
		child.queue_free()
		
	# Only display top 10
	for i in range(min(scores.size(), 10)):
		
		leaderboard_vbox.add_theme_constant_override("separation", 20)
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
		# --- Rank ---
		var rank_label = Label.new()
		rank_label.text = str(i + 1)
		rank_label.custom_minimum_size.x = 220
		rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	
		# --- Name ---
		var name_label = Label.new()
		name_label.text = scores[i]["initials"]
		name_label.custom_minimum_size.x = 150
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	
		# --- Score ---
		var score_label = Label.new()
		score_label.text = str(scores[i]["score"])
		score_label.custom_minimum_size.x = 120
		score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
		# Add labels to row
		row.add_child(rank_label)
		row.add_child(name_label)
		row.add_child(score_label)
		
		# Apply arcade font to each label in the row
		rank_label.add_theme_font_override("font", leaderboard_font)
		rank_label.add_theme_font_size_override("font_size", 20)
		name_label.add_theme_font_override("font", leaderboard_font)
		name_label.add_theme_font_size_override("font_size", 20)
		score_label.add_theme_font_override("font", leaderboard_font)
		score_label.add_theme_font_size_override("font_size", 20)
		
		# Add row to VBox
		leaderboard_vbox.add_child(row)

func _return_to_game() -> void:
	_waiting = false
	Global.is_attract_mode = true
	get_tree().reload_current_scene()
