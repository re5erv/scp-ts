extends Node

@export var scp_939_scene: PackedScene
@export var spawn_points: Array[NodePath] = []
@export var event_doors: Array[NodePath] = []

var event_timer = 0.0
var event_interval = 30.0
var current_939 = null

func _ready():
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.show_news("ДОБРО ПОЖАЛОВАТЬ В ЗОНУ 19. СИСТЕМА ОХРАНЫ АКТИВИРОВАНА.")

func _process(delta):
	event_timer += delta
	if event_timer >= event_interval:
		event_timer = 0.0
		trigger_random_event()

func trigger_random_event():
	var event_type = randi() % 3
	var hud = get_tree().get_first_node_in_group("hud")
	
	if event_type == 0:
		if hud:
			hud.show_news("ВНИМАНИЕ: НАРУШЕНИЕ СОДЕРЖАНИЯ. SCP-173 ПОКИНУЛ КАМЕРУ.")
			
	elif event_type == 1:
		if hud:
			hud.show_news("ОБНАРУЖЕН SCP-939 В ТЕХНИЧЕСКОЙ ЗОНЕ. СОХРАНЯЙТЕ ТИШИНУ.")
		spawn_939()
		
	elif event_type == 2:
		if hud:
			hud.show_news("MTF ОТРЯД ЭПСИЛОН-11 ПРИБЫЛ В КОМПЛЕКС. ОЖИДАЙТЕ ПОМОЩИ.")

func spawn_939():
	if not scp_939_scene or spawn_points.is_empty():
		return
	
	if is_instance_valid(current_939):
		return
		
	if event_doors.size() > 0:
		var door = get_node(event_doors.pick_random())
		if is_instance_valid(door) and door.has_method("play_door_event"):
			door.play_door_event()
			
	var point = get_node(spawn_points.pick_random())
	current_939 = scp_939_scene.instantiate()
	current_939.global_position = point.global_position
	get_tree().current_scene.add_child(current_939)
	
	current_939.tree_exited.connect(func(): current_939 = null)
