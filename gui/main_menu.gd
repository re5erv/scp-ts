extends Node

@export_file("*.tscn") var game_scene: String

@onready var play_button: Button = $VBoxContainer/Play
@onready var exit_button: Button = $VBoxContainer/Exit
@onready var menu_music = get_node_or_null("Menu")

func _ready():
	# In case we come here from a paused game
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	play_button.pressed.connect(_on_play_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	
	if is_instance_valid(menu_music) and not menu_music.playing:
		menu_music.play()

func _on_play_pressed():
	if game_scene == "":
		push_error("MainMenu: game_scene is not set in the inspector")
		return
	get_tree().change_scene_to_file(game_scene)

func _on_exit_pressed():
	get_tree().quit()
