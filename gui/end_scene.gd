extends CanvasLayer

const DEAD_PIC = preload("res://other/DeadPic.png")
const LIFE_PIC = preload("res://other/LifePic.png")

@export_file("*.tscn") var main_menu_scene: String

@onready var label: Label = $VBoxContainer/Label
@onready var restart_button: Button = $VBoxContainer/Restart_Button
@onready var menu_button: Button = $VBoxContainer/Menu_Button
@onready var status_pic: TextureRect = $StatusPic
@onready var menu_music = get_node_or_null("Menu")

func _ready():
	add_to_group("end_scene")
	process_mode = Node.PROCESS_MODE_ALWAYS  
	visible = false
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func show_end(survived: bool):
	if visible: return
	label.text = "Вы спаслись" if survived else "Вы погибли"
	status_pic.texture = LIFE_PIC if survived else DEAD_PIC
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(menu_music): menu_music.play()
	get_tree().paused = true

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed():
	get_tree().paused = false
	if main_menu_scene != "":
		get_tree().change_scene_to_file(main_menu_scene)
