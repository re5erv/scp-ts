extends Node

@export var scp_939_scene: PackedScene
@export var scp_173_scene: PackedScene

@export var alarm_1: AudioStreamPlayer
@export var alarm_2: AudioStreamPlayer
@export var shooting_1: AudioStreamPlayer
@export var shooting_2: AudioStreamPlayer
@export var shooting_3: AudioStreamPlayer
@export var announcer: AudioStreamPlayer 

var spawns_939: Array = []
var spawns_173: Array = []
var event_doors: Array = []

var current_939 = null
var current_173 = null
var shooting_timer = 0.0
var game_time = 0.0
var events_triggered = []
var dog_spawn_timer = 0.0

var hud = null
var is_announcing = false

func _ready():
	var parent = get_parent()
	
	var spawns_node = parent.get_node_or_null("Spawns")
	if spawns_node:
		for child in spawns_node.get_children():
			if "SpawnD1" in child.name or "SpawnD2" in child.name:
				spawns_939.append(child)
			elif "SpawnD3" in child.name:
				spawns_173.append(child)

	var doors_node = parent.get_node_or_null("EventDoors")
	if doors_node:
		for child in doors_node.get_children():
			event_doors.append(child)

	await get_tree().process_frame
	hud = get_tree().get_first_node_in_group("hud")
	
	if hud:
		play_announcement("ВНИМАНИЕ: НАРУШЕНИЕ УСЛОВИЙ СОДЕРЖАНИЯ.", 0.0, 9.19)
	else:
		print("ОШИБКА: HUD не найден!")

func _process(delta):
	if not is_instance_valid(hud): return

	game_time += delta

	# Перестрелка
	shooting_timer += delta
	if shooting_timer >= 10.0:
		shooting_timer = 0.0
		var sounds = [shooting_1, shooting_2, shooting_3]
		var sound = sounds.pick_random()
		if is_instance_valid(sound): 
			sound.play()

	# --- СОБЫТИЯ ---
	if not is_announcing:
		if game_time >= 5.0 and not events_triggered.has(1):
			events_triggered.append(1)
			if is_instance_valid(alarm_1): alarm_1.play()
			spawn_939_from_door()
			
		elif game_time >= 20.0 and not events_triggered.has(2):
			events_triggered.append(2)
			play_announcement("РАЗГЕРМЕТИЗАЦИЯ ТРУБОПРОВОДА. ИСПОЛЬЗУЙТЕ СРЕДСТВА ЗАЩИТЫ.", 30.29, 42.54)
			
		elif game_time >= 25.0 and not events_triggered.has(3):
			events_triggered.append(3)
			play_announcement("ВНИМАНИЕ! SCP-939 ПОКИНУЛ КАМЕРУ. НАЙДИТЕ УКРЫТИЕ.", 9.19, 20.02)
			
		elif game_time >= 180.0 and not events_triggered.has(4):
			events_triggered.append(4)
			if is_instance_valid(alarm_2): alarm_2.play()
			play_announcement("SCP-173 ПОКИНУЛ КАМЕРУ СОДЕРЖАНИЯ.", 20.02, 30.29)
			spawn_173()
			
		elif game_time >= 360.0 and not events_triggered.has(5):
			events_triggered.append(5)
			play_announcement("МОБИЛЬНАЯ ОПЕРАТИВНАЯ ГРУППА ЭПСИЛОН-11 ПРИБЫЛА НА ОБЪЕКТ.", 42.54, 52.46)
			
		elif game_time >= 480.0 and not events_triggered.has(6):
			events_triggered.append(6)
			play_announcement("НАЧАТ ПРОТОКОЛ СДЕРЖИВАНИЯ. ПРОВОДИТСЯ ЗАЧИСТКА СЕКТОРА.", 52.46, 69.0)

	
	if game_time > 5.0:
		dog_spawn_timer += delta
		if dog_spawn_timer >= 30.0:
			dog_spawn_timer = 0.0
			if not is_instance_valid(current_939):
				if is_instance_valid(alarm_1): alarm_1.play()
				spawn_939_from_door()
				
	if game_time >= 600.0 and not events_triggered.has(7):
		events_triggered.append(7)
		var player = get_tree().get_first_node_in_group("player")
		var end_scene = get_tree().get_first_node_in_group("end_scene")
		if is_instance_valid(player) and not player.is_dead and is_instance_valid(end_scene):
			end_scene.show_end(true)

func play_announcement(text: String, start_time: float, end_time: float):
	if not is_instance_valid(hud) or not is_instance_valid(announcer): return
	
	is_announcing = true
	hud.show_news(text)
	
	announcer.stop()
	announcer.play(start_time)
	
	var duration = end_time - start_time
	await get_tree().create_timer(duration, false).timeout
	
	announcer.stop()
	is_announcing = false

func spawn_939_from_door():
	if not scp_939_scene or spawns_939.is_empty(): return
	if is_instance_valid(current_939): return
	
	var idx = randi() % spawns_939.size()
	var point = spawns_939[idx]
	
	if event_doors.size() > idx:
		var door = event_doors[idx]
		if is_instance_valid(door) and door.has_method("play_door_event"):
			door.play_door_event()
			
	current_939 = scp_939_scene.instantiate()
	current_939.global_position = point.global_position
	get_tree().current_scene.add_child(current_939)
	current_939.tree_exited.connect(func(): current_939 = null)

func spawn_173():
	if not scp_173_scene or spawns_173.is_empty(): return
	if is_instance_valid(current_173): return
	
	var point = spawns_173[0]
	
	if event_doors.size() > 2:
		var door = event_doors[2]
		if is_instance_valid(door) and door.has_method("play_door_event"):
			door.play_door_event()
			
	current_173 = scp_173_scene.instantiate()
	current_173.global_position = point.global_position
	get_tree().current_scene.add_child(current_173)
	current_173.tree_exited.connect(func(): current_173 = null)
