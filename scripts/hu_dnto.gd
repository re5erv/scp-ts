extends CanvasLayer

@onready var health_bar: ProgressBar = $VBoxContainer/Health/ProgressBar
@onready var gas_bar: ProgressBar = $VBoxContainer/Gas/ProgressBar
@onready var tools_bar: ProgressBar = $VBoxContainer/Tools/ProgressBar

var max_health = 100.0
var current_health = 100.0
var max_gas = 100.0
var current_gas = 100.0
var max_tools = 3.0
var current_tools = 3.0

func _ready():
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_bar.modulate = Color(1.0, 0.5, 0.0) 
	
	gas_bar.max_value = max_gas
	gas_bar.value = current_gas
	gas_bar.modulate = Color(0.2, 0.8, 0.2) 
	
	tools_bar.max_value = max_tools
	tools_bar.value = current_tools
	tools_bar.modulate = Color(0.7, 0.7, 0.7) 



func take_damage(amount):
	current_health = clamp(current_health - amount, 0, max_health)
	health_bar.value = current_health
	if current_health <= 0:
		print("Game Over")

func use_gas(amount):
	current_gas = clamp(current_gas - amount, 0, max_gas)
	gas_bar.value = current_gas

func use_tool():
	if current_tools > 0:
		current_tools -= 1
		tools_bar.value = current_tools
		return true
	else:
		return false

func add_tool():
	current_tools = clamp(current_tools + 1, 0, max_tools)
	tools_bar.value = current_tools
