extends CharacterBody2D

@export var speed = 70.0
@export var chase_speed = 180.0
@export var hearing_range = 50.0
@export var search_radius = 400.0
@export var attack_range = 40.0
@export var break_radius = 150.0
@export var fade_speed = 2.0

@onready var sprite = $AnimatedSprite2D
@onready var ray = $RayCast2D
@onready var walk_sound = $Walk

var spawn_position = Vector2.ZERO
var target_object = null
var player = null
var is_chasing = false
var state = "SEARCH"
var state_timer = 0.0
var is_fading = false
var break_cooldown = 0.0

var step_timer = 0.0
var step_interval = 1.0
var ricochet_dir = Vector2.ZERO
var ricochet_timer = 0.0

func _ready():
	spawn_position = global_position
	player = get_tree().get_first_node_in_group("player")
	pick_new_target()

func _physics_process(delta):
	if not is_instance_valid(player) or player.is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		if sprite.animation != "default":
			sprite.play("default")
		step_timer = 0.0
		return

	if is_fading:
		modulate.a -= fade_speed * delta
		velocity = Vector2.ZERO
		if modulate.a <= 0.0:
			queue_free()
		return

	state_timer += delta
	if break_cooldown > 0.0:
		break_cooldown -= delta

	var dist_to_player = global_position.distance_to(player.global_position)
	
	if dist_to_player < hearing_range and has_line_of_sight(player.global_position):
		state = "CHASE"
		is_chasing = true
		state_timer = 0.0
	elif is_chasing and state_timer > 3.0:
		is_chasing = false
		state = "SEARCH"
		state_timer = 0.0
		pick_new_target()

	var base_direction = Vector2.ZERO
	var target_pos = global_position
	
	if state == "CHASE" and is_instance_valid(player):
		target_pos = player.global_position
		base_direction = global_position.direction_to(target_pos)
		if dist_to_player < attack_range:
			player.take_damage(100)
			
	elif state == "SEARCH":
		if is_instance_valid(target_object) and not target_object.is_broken:
			target_pos = target_object.global_position
			base_direction = global_position.direction_to(target_pos)
			
			if global_position.distance_to(target_pos) < break_radius:
				if target_object.has_method("force_break"):
					target_object.force_break()
				target_object = null
				break_cooldown = 0.5
		else:
			if break_cooldown <= 0.0:
				pick_new_target()
				if not is_instance_valid(target_object):
					if state_timer > 1.5:
						state = "RETURN"
						state_timer = 0.0
			else:
				velocity = Vector2.ZERO
			
	elif state == "RETURN":
		target_pos = spawn_position
		base_direction = global_position.direction_to(target_pos)
		
		if global_position.distance_to(spawn_position) < 20.0:
			is_fading = true
			velocity = Vector2.ZERO

	# --- ЛОГИКА РИКОШЕТА (ОБХОДА) ---
	if ricochet_timer > 0.0:
		ricochet_timer -= delta
		velocity = ricochet_dir * (chase_speed if state == "CHASE" else speed)
		# Если он прошел немного по рикошету, он снова пытается идти прямо
		if ricochet_timer <= 0.0:
			velocity = base_direction * (chase_speed if state == "CHASE" else speed)
	else:
		velocity = base_direction * (chase_speed if state == "CHASE" else speed)

	# Обновляем скорость и двигаемся
	if velocity.length() > 1.0:
		rotation = velocity.angle() + PI / 2.0
		if sprite.animation != "Walk":
			sprite.play("Walk")
			
		step_timer -= delta
		if step_timer <= 0.0:
			step_timer = step_interval
			if is_instance_valid(walk_sound):
				walk_sound.pitch_scale = randf_range(0.85, 1.15)
				walk_sound.play()
	else:
		if sprite.animation != "default":
			sprite.play("default")
		step_timer = 0.0
		
	move_and_slide()

	# Проверяем, врезался ли он во что-то после движения
	if get_slide_collision_count() > 0 and ricochet_timer <= 0.0:
		var collision = get_slide_collision(0)
		var normal = collision.get_normal()
		
		# Если это не открытая дверь, отскакиваем
		var is_open_door = false
		var collider = collision.get_collider()
		if is_instance_valid(collider):
			if collider.name.to_lower().contains("door"):
				if "is_open" in collider and collider.is_open:
					is_open_door = true
				elif "is_closed" in collider and not collider.is_closed:
					is_open_door = true
					
		# Если это не открытая дверь (то есть стена или закрытая дверь) - делаем рикошет
		if not is_open_door:
			var reflect_dir = velocity.bounce(normal)
			
			# Добавляем немного случайности, чтобы он не бегал по идеальному треугольнику
			var random_angle = randf_range(-0.3, 0.3) 
			ricochet_dir = reflect_dir.rotated(random_angle).normalized()
			ricochet_timer = 0.5 # Отскакиваем полсекунды

func pick_new_target():
	var objects = get_tree().get_nodes_in_group("breakable_objects")
	var best_target = null
	var min_dist = search_radius
	
	for obj in objects:
		if obj == target_object:
			continue
		if "is_broken" in obj and obj.is_broken:
			continue
			
		var dist = global_position.distance_to(obj.global_position)
		if dist < min_dist:
			if has_line_of_sight(obj.global_position):
				min_dist = dist
				best_target = obj
	
	target_object = best_target
	if target_object == null:
		if state_timer > 1.5:
			state = "RETURN"
			state_timer = 0.0

func has_line_of_sight(target_pos: Vector2) -> bool:
	if not is_instance_valid(ray): return true
	
	ray.target_position = to_local(target_pos)
	ray.force_raycast_update()
	
	if ray.is_colliding():
		var collider = ray.get_collider()
		if collider == player:
			return true
		if collider.has_method("force_break"):
			return true
		if collider.name.to_lower().contains("door"):
			return false
		return false
		
	return true
