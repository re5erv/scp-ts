extends CanvasLayer

@export_file("*.tscn") var main_menu_scene: String

@onready var cont_button: Button = $VBoxContainer/Cont_Button
@onready var restart_button: Button = $VBoxContainer/Restart_Button
@onready var menu_button: Button = $VBoxContainer/Menu_Button
@onready var menu_music = get_node_or_null("Menu")

var prev_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_VISIBLE

func _ready():
	add_to_group("pause_scene")
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	visible = false
	cont_button.pressed.connect(resume)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func _input(event):
	if not event.is_action_pressed("pause"): return  # ESC
	get_viewport().set_input_as_handled()
	if visible:
		resume()
	elif _can_pause():
		pause()

func _can_pause() -> bool:

	var end_scene = get_tree().get_first_node_in_group("end_scene")
	if is_instance_valid(end_scene) and end_scene.visible:
		return false

	var player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player) and player.is_dead:
		return false
	return true

func pause():
	visible = true
	prev_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(menu_music): menu_music.play()
	get_tree().paused = true

func resume():
	visible = false
	Input.mouse_mode = prev_mouse_mode
	if is_instance_valid(menu_music): menu_music.stop()
	get_tree().paused = false

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed():
	if main_menu_scene == "":
		push_error("PauseScene: main_menu_scene is not set")
		return
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)
