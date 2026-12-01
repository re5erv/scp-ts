extends Node2D

@export var button_scene: PackedScene
@export var repair_cost: float = 20.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var spawned_button = null
var is_broken = false

func _ready():
	add_to_group("breakable_objects")
	add_to_group("wires") 
	update_visuals()

func force_break():
	if is_broken: return
	is_broken = true
	update_visuals()
	
	if button_scene and spawned_button == null:
		spawned_button = button_scene.instantiate()
		add_child(spawned_button)
		spawned_button.position = Vector2.ZERO
		spawned_button.cost = repair_cost 
		spawned_button.action_name = "Починить"

func update_visuals():
	if is_instance_valid(sprite):
		if is_broken: 
			sprite.play("broken") 
			$Electro.play()
		else: 
			sprite.play("fine")
			$Electro.stop()

func on_button_pressed(_action_name):
	if not is_broken: return
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.use_tool_amount(repair_cost)
		
	is_broken = false
	update_visuals()
	
	if is_instance_valid(spawned_button):
		spawned_button.queue_free()
		spawned_button = null
