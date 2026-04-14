extends Control

#@export var game_manager : Node
@onready var game_manager = %GameManager

var selected_index := 0  # 0 = Resume, 1 = Quit

var resume_selected := preload("res://assets/interface/pauseScreen_resumeSelected.png")
var quit_selected   := preload("res://assets/interface/pauseScreen_quitSelected.png")

@onready var menu_image: TextureRect = $MenuImage

# Called when the node enters the scene tree for the first time.
func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	if game_manager:
		game_manager.toggle_game_paused.connect(_on_game_manager_toggle_game_paused)
	else:
		push_error("pause menu: game_manager is not assigned!")
	#game_manager.connect("toggle_game_paused", _on_game_manager_toggle_game_paused)


func _on_game_manager_toggle_game_paused(is_paused : bool):
	if(is_paused):
		selected_index = 0 
		update_selection()
		show()
		await get_tree().process_frame
	else:
		hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause_menu()
		get_viewport().set_input_as_handled()
		return
	
	if not visible:
		return
	
	if event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		selected_index = 1 - selected_index  # toggle between 0 and 1
		update_selection()
		get_viewport().set_input_as_handled()
	
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if selected_index == 0:
			_on_resume_pressed()
		else:
			_on_quit_pressed()
		
	
	elif event.is_action_pressed("ui_cancel"):
		_on_resume_pressed()
		get_viewport().set_input_as_handled()
	

func toggle_pause_menu():
	if get_tree().paused == false:
		selected_index = 0 
		update_selection()
		get_tree().paused = true
		show()
		await get_tree().process_frame
	else:
		get_tree().paused = false
		hide()
		
func update_selection():
	menu_image.texture = resume_selected if selected_index == 0 else quit_selected

func _on_resume_pressed() -> void:
	toggle_pause_menu()

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
