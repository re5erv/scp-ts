extends Node2D

@export var button_scene: PackedScene 
@export_enum("tool", "gas") var station_type: String = "tool" 

@onready var hud = get_tree().get_first_node_in_group("hud")
var spawned_button = null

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
		spawned_button.show()

func on_button_pressed(_action_name):
	if not hud: return
	
	if station_type == "tool":
		hud.add_tool()
	elif station_type == "gas":
		hud.current_gas = hud.max_gas
		hud.gas_bar.value = hud.current_gas
