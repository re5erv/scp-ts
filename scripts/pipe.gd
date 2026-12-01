extends Node2D

@export var button_scene: PackedScene 
@export var smoke_scene: PackedScene
@export var repair_cost: float = 40.0

@export_group("Gas")
@export var spread_interval: float = 1.0  # seconds between waves
@export var smokes_per_wave: int = 5
@export var radius_step: float = 60.0     # how far the gas front moves each wave (pixels)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var spawned_button = null
var spawned_smokes: Array = []
var is_broken = false
var _gas_generation: int = 0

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
		spawned_button.cost = repair_cost
		spawned_button.action_name = "Починить"
	
	_spread_gas()

func _spread_gas() -> void:
	var shapes := _get_gas_shapes()
	if shapes.is_empty() or not smoke_scene:
		push_warning("Gas: no GasArea shapes found (add GasArea to group 'gas_area')")
		return
	
	# New generation stops any older spreading loop of this pipe
	_gas_generation += 1
	var generation := _gas_generation
	var max_radius := _get_max_gas_radius(shapes)
	var radius := radius_step
	
	while is_broken and generation == _gas_generation and radius <= max_radius + radius_step:
		for _i in range(smokes_per_wave):
			var point = _find_gas_point(shapes, radius)
			if point != null:
				_spawn_smoke(point)
		radius += radius_step
		await get_tree().create_timer(spread_interval).timeout

func _spawn_smoke(point: Vector2) -> void:
	var smoke = smoke_scene.instantiate()
	add_child(smoke)
	smoke.global_position = point
	spawned_smokes.append(smoke)

# Random point in a ring around the pipe that is also inside the gas zone
func _find_gas_point(shapes: Array[CollisionShape2D], radius: float) -> Variant:
	for _i in range(30):
		var angle := randf() * TAU
		var distance := randf_range(maxf(radius - radius_step, 0.0), radius)
		var point := global_position + Vector2.from_angle(angle) * distance
		if _is_inside_gas_zone(point, shapes):
			return point
	return null

func _is_inside_gas_zone(point: Vector2, shapes: Array[CollisionShape2D]) -> bool:
	for node in shapes:
		var size: Vector2 = (node.shape as RectangleShape2D).size
		var local_point: Vector2 = node.to_local(point)
		if Rect2(-size / 2.0, size).has_point(local_point):
			return true
	return false

func _get_gas_shapes() -> Array[CollisionShape2D]:
	var result: Array[CollisionShape2D] = []
	for area in get_tree().get_nodes_in_group("gas_area"):
		for child in area.get_children():
			if child is CollisionShape2D and child.shape is RectangleShape2D and not child.disabled:
				result.append(child)
	return result

# Distance from the pipe to the farthest corner of any gas rectangle
func _get_max_gas_radius(shapes: Array[CollisionShape2D]) -> float:
	var result := 0.0
	for node in shapes:
		var half: Vector2 = (node.shape as RectangleShape2D).size / 2.0
		var corners := [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]
		for corner in corners:
			result = maxf(result, global_position.distance_to(node.to_global(corner)))
	return result

func update_visuals():
	if is_instance_valid(sprite):
		if is_broken: 
			sprite.play("broken") 
			$Hiss.play()
		else: 
			sprite.play("fine")
			$Hiss.stop()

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
		
	for smoke in spawned_smokes:
		if is_instance_valid(smoke): smoke.queue_free()
	spawned_smokes.clear()
