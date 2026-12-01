extends CharacterBody2D

@export var normal_speed = 110.0
@export var enraged_speed = 400.0
@export var kill_distance = 20.0
@export var look_angle_threshold = 0.3
@export var max_invisible_time = 0.5
@export var wander_angle_deg = 50.0  
@export var wander_change_time = 0.4  
@onready var ray = $RayCast2D

@onready var sprite = $Sprite2D
@onready var stone_drag = get_node_or_null("StoneDrag")
@onready var horror = get_node_or_null("Horror1")
@onready var player = get_tree().get_first_node_in_group("player")

var invisible_timer = 0.0
var is_invisible = false
var is_enraged = false
var has_blinked_once = false

var wander_offset = 0.0
var wander_target = 0.0
var wander_timer = 0.0

func _ready():
	# Spawn sound
	if is_instance_valid(horror): horror.play()

func _set_drag_sound(moving: bool):
	if not is_instance_valid(stone_drag): return
	if moving and not stone_drag.playing:
		stone_drag.play()
	elif not moving and stone_drag.playing:
		stone_drag.stop()

func _get_move_direction(direction_to_player: Vector2, delta: float) -> Vector2:
	wander_timer -= delta
	if wander_timer <= 0.0:
		wander_timer = randf_range(wander_change_time * 0.5, wander_change_time * 1.5)
		wander_target = deg_to_rad(randf_range(-wander_angle_deg, wander_angle_deg))
	wander_offset = lerp_angle(wander_offset, wander_target, 5.0 * delta)
	return direction_to_player.rotated(wander_offset)

func _physics_process(delta):
	if not is_instance_valid(player) or player.is_dead:
		player = get_tree().get_first_node_in_group("player")
		velocity = Vector2.ZERO
		_set_drag_sound(false)
		if is_instance_valid(sprite): sprite.visible = true
		return

	var dist = global_position.distance_to(player.global_position)
	
	var direction_to_player = global_position.direction_to(player.global_position)
	var player_forward = Vector2.UP.rotated(player.rotation)
	var dot = player_forward.dot(-direction_to_player)

	if dist < kill_distance:
		if dot < look_angle_threshold:
			player.take_damage(100.0)
		velocity = Vector2.ZERO
		_set_drag_sound(false)
		move_and_slide()
		return

	if is_instance_valid(ray) and is_instance_valid(player):
		ray.target_position = to_local(player.global_position)
		ray.force_raycast_update()
		
		if ray.is_colliding():
			var collider = ray.get_collider()
			if collider != player:
				velocity = Vector2.ZERO
				_set_drag_sound(false)
				if is_instance_valid(sprite): sprite.visible = true
				return
	
	if dot < look_angle_threshold:
		if has_blinked_once:
			is_enraged = true
		
		var move_dir = _get_move_direction(direction_to_player, delta)
			
		if is_enraged:
			velocity = move_dir * enraged_speed
			rotation = move_dir.angle() + PI / 2.0
			is_invisible = false
			if is_instance_valid(sprite): sprite.visible = true
		else:
			velocity = move_dir * normal_speed
			rotation = move_dir.angle() + PI / 2.0
			
			if not is_invisible:
				is_invisible = true
				invisible_timer = randf_range(0.1, max_invisible_time)
				if is_instance_valid(sprite): sprite.visible = false
			else:
				invisible_timer -= delta
				if invisible_timer <= 0.0:
					is_invisible = false
					has_blinked_once = true
					if is_instance_valid(sprite): sprite.visible = true
	else:
		velocity = Vector2.ZERO
		is_invisible = false
		is_enraged = false
		has_blinked_once = false
		if is_instance_valid(sprite): sprite.visible = true
	
	_set_drag_sound(velocity != Vector2.ZERO)
	move_and_slide()
