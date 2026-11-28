extends Area2D

@export var hold_time_needed: float = 2.0 
@export var action_name: String = "Починить" 

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var label: Label = $AnimatedSprite2D/Label

var is_holding: bool = false
var hold_timer: float = 0.0
var life_timer: float = 0.0 
var max_life_time: float = 5.0 

func _ready():
	add_to_group("interact_buttons")
	if is_instance_valid(label):
		label.text = action_name
	hide()
	
	var frame_count = sprite.sprite_frames.get_frame_count("hold")
	if frame_count > 0:
		sprite.sprite_frames.set_animation_speed("hold", frame_count / hold_time_needed)
		sprite.sprite_frames.set_animation_loop("hold", false)

func _process(delta: float) -> void:
	if visible and not is_holding:
		life_timer += delta
		if life_timer >= max_life_time:
			queue_free() 

	if is_holding:
		hold_timer += delta
		if hold_timer >= hold_time_needed:
			finish_action()

func start_hold():
	if not visible: return
	is_holding = true
	hold_timer = 0.0
	life_timer = 0.0 
	sprite.play("hold")

func stop_hold():
	if not visible: return
	is_holding = false
	sprite.stop()
	sprite.frame = 0
	hold_timer = 0.0

func finish_action():
	is_holding = false
	hide()
	
	var parent = get_parent()
	if parent and parent.has_method("on_button_pressed"):
		parent.on_button_pressed(action_name)
		
	queue_free()
