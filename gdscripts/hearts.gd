
extends HBoxContainer

@export var max_health: int = 3  # total number of hearts

# Preload all 6 character life icons
const CHAR_ICONS := {
	"barb_blue":   preload("res://assets/interface/CharacterLives/barbLife_BLUE.png"),
	"barb_red":   preload("res://assets/interface/CharacterLives/barbLife_RED.png"),
	"karla_blue":  preload("res://assets/interface/CharacterLives/karlaLife_BLUE.png"),
	"karla_red":  preload("res://assets/interface/CharacterLives/karlaLife_RED.png"),
	"bruce_blue":  preload("res://assets/interface/CharacterLives/bruceLife_BLUE.png"),
	"bruce_red":  preload("res://assets/interface/CharacterLives/bruceLife_RED.png"),
	"kevin_blue":  preload("res://assets/interface/CharacterLives/kevinLife_BLUE.png"),
	"kevin_red":  preload("res://assets/interface/CharacterLives/kevinLife_RED.png"),
	"jesse_blue":  preload("res://assets/interface/CharacterLives/chaneyLife_BLUE.png"),
	"jesse_red":  preload("res://assets/interface/CharacterLives/chaneyLife_RED.png"),
	"lorenzo_blue":preload("res://assets/interface/CharacterLives/lozoLife_BLUE.png"),
	"lorenzo_red":preload("res://assets/interface/CharacterLives/lozoLife_RED.png"),
}

@onready var heart_nodes := [$Heart1, $Heart2, $Heart3]

func set_character(char_id: String, player_index: int = 1) -> void:
	var color := "blue" if player_index == 1 else "red"
	
	var id := char_id
	var key := "%s_%s" % [id, color]
	var tex = CHAR_ICONS.get(key)
	if tex == null:
		push_warning("No life icon found for character: %s" % key)
		return
	for heart in heart_nodes:
		heart.texture = tex


# Call this when the player takes damage
func update_hearts(current_health: int) -> void:
	for i in range(max_health):
		var heart = get_child(i) as TextureRect
		heart.visible = i < current_health
