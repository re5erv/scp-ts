extends Node2D

@export var button_scene: PackedScene 
@export var smoke_scene: PackedScene
@export var repair_cost: float = 40.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var spawned_button = null
var spawned_smokes: Array = []
var is_broken = false

func _ready():
	add_to_group("breakable_objects")
	update_visuals()

func force_break():
	if is_broken: return
	is_broken = true
	update_visuals()
	
	if button_scene and spawned_button == null:
		spawned_button = button_scene.instantiate()
		add_child(spawned_button)
		spawned_button.position = Vector2.ZERO
		
	if smoke_scene:
		for i in range(3):
			var new_smoke = smoke_scene.instantiate()
			add_child(new_smoke)
			var angle = randf_range(0, TAU) 
			var distance = randf_range(20.0, 60.0)
			new_smoke.position = Vector2(cos(angle), sin(angle)) * distance 
			spawned_smokes.append(new_smoke)

func update_visuals():
	if is_instance_valid(sprite):
		if is_broken: sprite.play("broken")
		else: sprite.play("fine")

func on_button_pressed(_action_name):
	if not is_broken: return
	
	var player = get_tree().get_first_node_in_group("player")
	if player and player.current_tools < repair_cost:
		return
	if player:
		player.use_tool_amount(repair_cost)
		
	is_broken = false
	update_visuals()
	
	if is_instance_valid(spawned_button):
		spawned_button.queue_free()
		spawned_button = null
		
	for smoke in spawned_smokes:
		if is_instance_valid(smoke): smoke.queue_free()
	spawned_smokes.clear()
