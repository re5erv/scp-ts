extends Node

const HOVER_SOUND_PATH := "res://sounds/Focus.ogg"
const CLICK_SOUND_PATH := "res://sounds/Click.ogg"

var hover_player: AudioStreamPlayer
var click_player: AudioStreamPlayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	hover_player = _make_player(HOVER_SOUND_PATH)
	click_player = _make_player(CLICK_SOUND_PATH)
	
	get_tree().node_added.connect(_on_node_added)
	_connect_existing(get_tree().root)

func _make_player(path: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists(path):
		player.stream = load(path)
	else:
		push_warning("UiSounds: sound not found: " + path)
	add_child(player)
	return player

func _connect_existing(node: Node):
	_on_node_added(node)
	for child in node.get_children():
		_connect_existing(child)

func _on_node_added(node: Node):
	var btn := node as Button
	if btn == null or btn.has_meta("ui_sound"): return
	btn.set_meta("ui_sound", true)
	btn.mouse_entered.connect(_play_hover.bind(btn))
	btn.pressed.connect(_play_click)

func _play_hover(btn: Button):
	if btn.disabled: return
	_play(hover_player)

func _play_click():
	_play(click_player)

func _play(player: AudioStreamPlayer):
	if player.stream:
		player.play()
