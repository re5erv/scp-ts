extends Area2D

@export var hold_time_needed: float = 2.0 
@export var action_name: String = "Починить" 
@export var cost: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var label: Label = $AnimatedSprite2D/Label

var is_holding: bool = false
var hold_timer: float = 0.0
var is_indicator: bool = false

func _ready():
	add_to_group("interact_buttons")
	if is_instance_valid(label):
		label.text = action_name
	hide()
	
	var frame_count = sprite.sprite_frames.get_frame_count("hold")
	if frame_count > 0:
		sprite.sprite_frames.set_animation_speed("hold", frame_count / maxf(hold_time_needed, 0.1))
		sprite.sprite_frames.set_animation_loop("hold", false)

func refresh_indicator():
	if is_indicator:
		var parent = get_parent()
		if parent and parent.has_method("update_button_visual"):
			parent.update_button_visual()

func _process(delta: float) -> void:
	global_rotation = 0
	
	if is_holding:
		hold_timer += delta
		if hold_timer >= hold_time_needed and not is_indicator:
			finish_action()

func start_hold():
	if not visible: return
	
	var player = get_tree().get_first_node_in_group("player")
	var parent = get_parent()
	
	# Если это труба или провод (проверка ресурсов)
	if action_name != "Дверь" and action_name != "Инструмент" and action_name != "Противогаз":
		if player and player.current_tools < cost:
			if is_instance_valid(player) and player.has_node("Tool2"):
				player.get_node("Tool2").play()
			return
			
	is_holding = true
	hold_timer = 0.0
	
	if not is_indicator:
		sprite.play("hold")
		if is_instance_valid(player) and player.has_node("Tool1"):
			if not player.get_node("Tool1").playing:
				player.get_node("Tool1").play()
		
	# Если это станок, даем ему команду начать (он сам проверит, полный ли ресурс)
	if parent and parent.has_method("start_hold"):
		parent.start_hold()

func stop_hold():
	if not visible: return
	is_holding = false
	if not is_indicator:
		sprite.stop()
		sprite.frame = 0
	hold_timer = 0.0
	
	var player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player) and player.has_node("Tool1"):
		player.get_node("Tool1").stop()

func finish_action():
	is_holding = false
	
	var player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player) and player.has_node("Tool1"):
		player.get_node("Tool1").stop()
		
	var parent = get_parent()
	if parent and parent.has_method("on_button_pressed"):
		parent.on_button_pressed(action_name)
		
	if action_name != "Дверь":
		hide()
		queue_free()

func update_progress(percent: float):
	if is_holding and not is_indicator: return
	sprite.stop()
	if percent >= 0.95: sprite.frame = 5
	elif percent >= 0.85: sprite.frame = 4
	elif percent >= 0.60: sprite.frame = 3
	elif percent >= 0.30: sprite.frame = 2
	elif percent >= 0.10: sprite.frame = 1
	else: sprite.frame = 0
