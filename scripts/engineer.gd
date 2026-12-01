extends CharacterBody2D

@export var move_speed = 175.0
@export var stop_distance = 8.0
@export var interact_range = 100.0
@export var max_health = 100.0
@export var max_gas = 100.0
@export var max_tools = 100.0

@onready var Torso_sprite = $Torso
@onready var Legs_sprite = $Torso/Legs
@onready var Mask_sprite = $Mask
@onready var hud = $HUDnto

var current_health = 100.0
var current_gas = 100.0
var current_tools = 100.0
var current_button = null
var is_in_smoke = false
var smoke_damage_timer = 0.0
var is_dead = false

var move_target = Vector2.ZERO
var has_move_target = false
var click_timer = 0.0
var is_clicking = false

var base_interact_range = 100.0
var current_interact_range = 100.0

signal health_changed(current, max_value)
signal gas_changed(current, max_value)
signal tools_changed(current, max_value)
signal died

func _ready():
	add_to_group("player")
	current_health = max_health
	current_gas = max_gas
	current_tools = max_tools
	base_interact_range = interact_range
	current_interact_range = interact_range
	
	if Torso_sprite: Torso_sprite.play("Larp")
	if Legs_sprite: Legs_sprite.play("Larp")
	if Mask_sprite: Mask_sprite.play("Larp")
	
	if hud and hud.has_method("bind_stats"):
		hud.bind_stats(self)
	
	gas_changed.connect(_on_gas_changed)
	
	health_changed.emit(current_health, max_health)
	gas_changed.emit(current_gas, max_gas)
	tools_changed.emit(current_tools, max_tools)
	update_mask_visibility()

func _on_gas_changed(_current, _max_value):
	update_mask_visibility()

func _physics_process(delta):
	if is_dead:
		return

	var mouse_angle = global_position.direction_to(get_global_mouse_position()).angle()
	rotation = mouse_angle + PI / 2.0

	if Input.is_action_just_pressed("walk"):
		is_clicking = true
		click_timer = 0.0
		move_target = get_global_mouse_position()

	if is_clicking:
		click_timer += delta

	if Input.is_action_pressed("walk"):
		has_move_target = false
		var target_position = get_global_mouse_position()
		var dist = global_position.distance_to(target_position)
		if dist > stop_distance:
			velocity = global_position.direction_to(target_position) * move_speed
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			move_and_slide()
	else:
		if is_clicking:
			if click_timer < 0.15:
				has_move_target = true
			is_clicking = false
			
		if has_move_target:
			var dist = global_position.distance_to(move_target)
			if dist > stop_distance:
				velocity = global_position.direction_to(move_target) * move_speed
				move_and_slide()
			else:
				has_move_target = false
				velocity = Vector2.ZERO
				move_and_slide()
		else:
			velocity = Vector2.ZERO
			move_and_slide()

	update_interact_button()

	if current_button:
		if Input.is_action_just_pressed("shoot"):
			current_button.start_hold()
			if current_button.get_parent().has_method("start_hold"):
				current_button.get_parent().start_hold()
				
			if current_button.action_name == "Дверь":
				current_button.finish_action()
				
		elif Input.is_action_just_released("shoot"):
			current_button.stop_hold()
			if current_button.get_parent().has_method("stop_hold"):
				current_button.get_parent().stop_hold()
			if current_button.hold_timer >= current_button.hold_time_needed * 0.9:
				if current_button.action_name != "Создать" and current_button.action_name != "Пополнить" and current_button.action_name != "Инструмент" and current_button.action_name != "Противогаз" and current_button.action_name != "Дверь":
					use_tool()

	if is_in_smoke:
		smoke_damage_timer += delta
		if smoke_damage_timer >= 1.0:
			smoke_damage_timer = 0.0
			if current_gas > 0.0:
				use_gas(10.0)
			else:
				take_damage(15.0)

	update_animations()

func take_damage(amount):
	if is_dead: return
	current_health = clampf(current_health - amount, 0.0, max_health)
	health_changed.emit(current_health, max_health)
	if current_health <= 0.0:
		die()

func use_gas(amount):
	current_gas = clampf(current_gas - amount, 0.0, max_gas)
	gas_changed.emit(current_gas, max_gas)
	update_mask_visibility()

func use_tool():
	if current_tools <= 0:
		return false
	current_tools -= 1
	tools_changed.emit(current_tools, max_tools)
	return true

func use_tool_amount(amount):
	if current_tools < amount:
		return false
	current_tools = clampf(current_tools - amount, 0.0, max_tools)
	tools_changed.emit(current_tools, max_tools)
	return true

func add_tool():
	current_tools = minf(current_tools + 1, max_tools)
	tools_changed.emit(current_tools, max_tools)

func update_mask_visibility():
	if Mask_sprite:
		Mask_sprite.visible = current_gas > 0.0

func die():
	is_dead = true
	velocity = Vector2.ZERO
	if Torso_sprite: Torso_sprite.play("Dead")
	if Legs_sprite: Legs_sprite.play("Dead")
	if Mask_sprite:
		Mask_sprite.play("Dead")
		$Damage3.play()
		update_mask_visibility()
	died.emit()
	
	await get_tree().create_timer(1.5).timeout
	var end_scene = get_tree().get_first_node_in_group("end_scene")
	if end_scene: end_scene.show_end(false)

func update_interact_button():
	if is_dead: return
	var closest_button = null
	var min_dist = current_interact_range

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
			if current_button.has_method("refresh_indicator"):
				current_button.refresh_indicator()

func update_animations():
	if is_dead: return
	
	if velocity.length() > 1.0:
		if Legs_sprite.animation != "Walk":
			Legs_sprite.play("Walk")
		if Torso_sprite.animation != "Walk":
			Torso_sprite.play("Walk")
		if Mask_sprite.animation != "Walk":
			Mask_sprite.play("Walk")
	else:
		if Legs_sprite.animation != "Larp":
			Legs_sprite.play("Larp")
		if Torso_sprite.animation != "Larp":
			Torso_sprite.play("Larp")
		if Mask_sprite.animation != "Larp":
			Mask_sprite.play("Larp")

	Legs_sprite.rotation = 0
	Legs_sprite.speed_scale = 1.0
	if Mask_sprite:
		Mask_sprite.rotation = 0
		Mask_sprite.speed_scale = 1.0
