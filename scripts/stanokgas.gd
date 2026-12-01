extends Node2D

@export var button_scene: PackedScene 
@export_enum("tool", "gas") var station_type: String = "tool" 
@export var fill_speed: float = 40.0

@onready var hud = get_tree().get_first_node_in_group("hud")
@onready var sound_full: AudioStreamPlayer2D = $Full
@onready var sound_full2: AudioStreamPlayer2D = $Full2

var spawned_button = null
var is_refueling: bool = false
var player = null

func _ready():
	if button_scene:
		spawned_button = button_scene.instantiate()
		add_child(spawned_button)
		spawned_button.position = Vector2(0, 0) 
		
		var label_node = spawned_button.get_node("AnimatedSprite2D/Label")
		if label_node:
			if station_type == "tool":
				label_node.text = "Инструмент"
				spawned_button.action_name = "Инструмент"
			elif station_type == "gas":
				label_node.text = "Противогаз"
				spawned_button.action_name = "Противогаз"
				
		spawned_button.is_indicator = true
		spawned_button.show()
		
		player = get_tree().get_first_node_in_group("player")
		update_button_visual()

func _process(delta):
	if is_refueling and player:
		if station_type == "tool":
			if player.current_tools < player.max_tools:
				player.current_tools = minf(player.current_tools + fill_speed * delta, player.max_tools)
				player.tools_changed.emit(player.current_tools, player.max_tools)
			else:
				stop_hold()
		elif station_type == "gas":
			if player.current_gas < player.max_gas:
				player.current_gas = minf(player.current_gas + fill_speed * delta, player.max_gas)
				player.gas_changed.emit(player.current_gas, player.max_gas)
			else:
				stop_hold()
				
		update_button_visual()

func on_button_pressed(_action_name):
	pass

func start_hold():
	if not player: return
	
	# Проверка: если уже все заполнено, играем звук ошибки и НЕ начинаем
	if station_type == "tool" and player.current_tools >= player.max_tools:
		if is_instance_valid(sound_full2): sound_full2.play()
		return
	if station_type == "gas" and player.current_gas >= player.max_gas:
		if is_instance_valid(sound_full2): sound_full2.play()
		return
		
	is_refueling = true
	if is_instance_valid(sound_full) and not sound_full.playing:
		sound_full.play()

func stop_hold():
	is_refueling = false
	if is_instance_valid(sound_full):
		sound_full.stop()

func update_button_visual():
	if not spawned_button: return
	
	if not player or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		
	if not player: return
	
	var percent = 0.0
	if station_type == "tool":
		percent = player.current_tools / player.max_tools
	elif station_type == "gas":
		percent = player.current_gas / player.max_gas
		
	if spawned_button.has_method("update_progress"):
		spawned_button.update_progress(percent)
