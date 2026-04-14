# initials_selector.gd
# Handles the 3-letter initial entry on the Game Over screen.
# The player uses a joystick to move between letter slots and cycle letters A-Z,
# then confirms their initials to submit to the leaderboard.

'''
-Script controls 3-letter initials selector on the Game Over screen
-Uses letter A-Z
-_input handles joystick navigation
-update_display() updates each letter label and highlights the current position
-get_initials builds 3 letter string to send to the txt file

Issues/Fixes
- Cursor going out of bounds -> Limit position using MAX_POS
- Highlight not updating correctly -> 
'''



extends Control

const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

signal initials_confirmed(initials: String)

# --- Font ---
# Preload arcade font to apply to letter labels
var initial_font = preload("res://fonts/arcade_font.ttf")

# The three letter display labels, one per initial slot
@onready var labels := [
	$Letter1,
	$Letter2,
	$Letter3
]

# Highlight assets — one per letter slot plus one for the Confirm position
# Only the highlight matching current_pos is visible at any time
@onready var highlights := [
	$Highlight1,
	$Highlight2,
	$Highlight3,
	$HighlightConfirm
]


var letter_indices := [0, 0, 0] # Current letter index for each slot, default AAA
var current_pos := 0  # Which slot the cursor is on (0, 1, 2 = letters, 3 = confirm)
var locked := true # When true, blocks all input (set before being shown and after confirming)
const MAX_POS := 3

var enabled := false
var _ready_frames := 0         # counts up after becoming visible


# --- Ready ---
# Called once when the node loads
func _ready():
	$GameOverTitle.play("default")
	$GameOverHeart.play("default")
	for label in labels:
		label.add_theme_font_override("font", initial_font)
		label.add_theme_font_size_override("font_size", 32)
	
	update_display()

func activate():
	enabled = true
	locked = false
	_ready_frames = 0
	letter_indices = [0, 0, 0]
	current_pos = 0
	update_display()

# --- Input ---
# Handles all joystick and keyboard navigation for the selector
func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
		
	if event.is_action_pressed("ui_left"):
		move_cursor(-1)
	elif event.is_action_pressed("ui_right"):
		move_cursor(1)
	elif event.is_action_pressed("ui_up"):
		if current_pos < 3:
			change_letter(-1)
	elif event.is_action_pressed("ui_down"):
		if current_pos < 3:
			change_letter(1)
	elif event.is_action_pressed("ui_accept"):
		if current_pos == 3:
			confirm()
	

# --- Change Letter ---
# Cycles the letter at the current slot up or down through A-Z
# wrapi ensures it wraps around (Z -> A and A -> Z)
func change_letter(dir: int):
	letter_indices[current_pos] = wrapi(
		letter_indices[current_pos] + dir, 0, LETTERS.length()
	)
	update_display()


func move_cursor(dir : int):
	current_pos = wrapi(current_pos + dir, 0, MAX_POS + 1)
	update_display()

# --- Update Display ---
# Refreshes all visuals to match current state
# Called after every input so the screen stays in sync
func update_display():
	for i in range(3):
		labels[i].text = LETTERS[letter_indices[i]]
		# Show highlight asset only on selected position, hide others
		highlights[i].visible = (i == current_pos)
		
	highlights[3].visible = (current_pos == 3)
		

# --- Get Initials ---
# Builds and returns the 3-letter initials string from current letter indices
func get_initials() -> String:
	return (
		LETTERS[letter_indices[0]] + 
		LETTERS[letter_indices[1]] + 
		LETTERS[letter_indices[2]]
	)

# --- Confirm ---
# Locks the selector and fires the signal with the completed initials
# game_over.gd listens for this signal to trigger saving and scene transition
func confirm():
	locked = true
	emit_signal("initials_confirmed", get_initials())
	
