extends Node2D

@export var break_interval: float = 5.0 
@export var is_broken: bool = false 
@export var button_scene: PackedScene 
@export var smoke_scene: PackedScene

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var timer: float = 0.0
var spawned_button = null
var spawned_smokes: Array = []

func _ready():
	update_visuals()
	if is_broken: break_pipe() 
	else: timer = break_interval

func _process(delta):
	if not is_broken:
		timer -= delta
		if timer <= 0.0: break_pipe()

func break_pipe():
	is_broken = true
	timer = 0.0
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
			new_smoke.position = Vector2(cos(angle), sin(angle)) * 20.0 
			spawned_smokes.append(new_smoke)

func update_visuals():
	if is_instance_valid(sprite):
		if is_broken: sprite.play("broken")
		else: sprite.play("fine")

func on_button_pressed(_action_name):
	is_broken = false
	timer = break_interval 
	update_visuals()
	
	if is_instance_valid(spawned_button):
		spawned_button.queue_free()
		spawned_button = null
		
	for smoke in spawned_smokes:
		if is_instance_valid(smoke): smoke.queue_free()
	spawned_smokes.clear()
