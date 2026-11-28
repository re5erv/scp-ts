extends CharacterBody2D

@export var move_speed = 175.0
@export var stop_distance = 8.0
@export var interact_range = 100.0
@onready var Torso_sprite = $Torso
@onready var Legs_sprite = $Torso/Legs
@onready var hud = $HUDnto

var current_button = null
var is_in_smoke = false
var smoke_damage_timer = 0.0

func _ready():
	add_to_group("player")
	if Torso_sprite: Torso_sprite.play("Larp")
	if Legs_sprite: Legs_sprite.play("Larp")

func _physics_process(delta):
	
	var mouse_angle = global_position.direction_to(get_global_mouse_position()).angle()
	rotation = mouse_angle + PI / 2.0

	if Input.is_action_pressed("walk"):
		var target_position = get_global_mouse_position()
		var dist = global_position.distance_to(target_position)
		if dist > stop_distance:
			velocity = global_position.direction_to(target_position) * move_speed
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			move_and_slide()
	else:
		velocity = Vector2.ZERO
		move_and_slide()

	update_interact_button()
	
	if current_button:
		if Input.is_action_just_pressed("shoot"):
			current_button.start_hold()
			
		elif Input.is_action_just_released("shoot"):
			current_button.stop_hold()
			
			if current_button.hold_timer >= current_button.hold_time_needed * 0.9:
				
				if current_button.action_name != "Создать" and current_button.action_name != "Пополнить":
					if hud:
						if hud.current_tools > 0:
							hud.current_tools -= 1
							hud.tools_bar.value = hud.current_tools

	if is_in_smoke:
		smoke_damage_timer += delta
		if smoke_damage_timer >= 1.0:
			smoke_damage_timer = 0.0
			if hud:
				if hud.current_gas > 0:
					hud.use_gas(10.0)
				else:
					hud.take_damage(15.0)

	update_animations()

func update_interact_button():
	var closest_button = null
	var min_dist = interact_range
	
	for btn in get_tree().get_nodes_in_group("interact_buttons"):
		var d = global_position.distance_to(btn.global_position)
		if d < min_dist:
			min_dist = d
			closest_button = btn
			
	if current_button != closest_button:
		if current_button:
			current_button.hide()
			if current_button.has_method("stop_hold"):
				current_button.stop_hold()
			
		current_button = closest_button
		
		if current_button:
			current_button.show()

func update_animations():
	if velocity.length() > 1.0:
		if Legs_sprite.animation != "Walk":
			Legs_sprite.play("Walk")
		if Torso_sprite.animation != "Walk":
			Torso_sprite.play("Walk")
	else:
		if Legs_sprite.animation != "Larp":
			Legs_sprite.play("Larp")
		if Torso_sprite.animation != "Larp":
			Torso_sprite.play("Larp")

	Legs_sprite.rotation = 0
	Legs_sprite.speed_scale = 1.0
