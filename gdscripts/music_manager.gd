extends Node

@onready var gameplay_music: AudioStreamPlayer = get_node("/root/main/music_manager/GameplayAudio")
@onready var gameplay_loops := [
	preload("res://sound/bgm_loop/LOOP_UpfortheChallenge.wav"),
	preload("res://sound/bgm_loop/LOOP_Race to the Finish.wav"),
	preload("res://sound/bgm_loop/LOOP_MysteriousCave.wav"),
	preload("res://sound/bgm_loop/LOOP_Kick Into Warpdrive!.wav"),
	preload("res://sound/bgm_loop/LOOP_Vicious Vortex.wav"),
]
@onready var vo_gameplay: AudioStreamPlayer = get_node_or_null("VO_Gameplay")

@onready var char_select_music: AudioStreamPlayer = get_node("/root/main/music_manager/SelectAudio")
@onready var char_select_loop := preload("res://sound/bgm_loop/LOOP_CheckThisOut-CharacterSelect.wav")

@onready var leaderboard_music: AudioStreamPlayer = get_node("/root/main/music_manager/LeaderboardAudio")
@onready var leaderboard_loop := preload("res://sound/bgm_loop/LOOP_NoHoldingBack.wav")

func _ready() -> void:
	#music.process_mode = Node.PROCESS_MODE_ALWAYS
	#if vo_gameplay:
		#vo_gameplay.process_mode = Node.PROCESS_MODE_ALWAYS
#
	## Assign the stream and start playing
	#music.stream = loop_stream
	#music.play()
	#character_select.selected.connect(play_music)
	return


func play_gameplay_music(play_music: int) -> void:
	gameplay_music.process_mode = Node.PROCESS_MODE_ALWAYS
	#if vo_gameplay:
		#vo_gameplay.process_mode = Node.PROCESS_MODE_ALWAYS
	if play_music >=0:
		gameplay_music.stream = gameplay_loops[play_music]
		#music.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		#music.stream.loop_begin = 0
		#music.stream.loop_end = 0
		
		gameplay_music.play()
	else:
		gameplay_music.stop()
	# Assign the stream and start playing
	#music.stream = loop_stream
	#music.play()
	return

## Method to Play and Stop the `CharacterSelect`
## Background Music during this phase
## param - play_music: bool
## return - void
func play_character_select_music(play_music: bool) -> void:
	char_select_music.process_mode = Node.PROCESS_MODE_ALWAYS
	if play_music:
		char_select_music.stream = char_select_loop
		char_select_music.play()
	else:
		char_select_music.stop()
	return


## Method to Play and stop the `Leaderboard`
## Background Music during this phase
## param - play_music: bool
## return - void
func play_leaderboard_music(play_music: bool) -> void:
	leaderboard_music.process_mode = Node.PROCESS_MODE_ALWAYS
	if play_music:
		leaderboard_music.stream = leaderboard_loop
		leaderboard_music.play()
	else:
		leaderboard_music.stop()
	return
