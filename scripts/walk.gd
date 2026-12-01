extends Node

@export var step_interval: float = 0.5

var step_timer = 0.0
var walk_sounds: Array = []
var parent_body: CharacterBody2D = null

func _ready():
	parent_body = get_parent()
	
	for child in get_children():
		if child is AudioStreamPlayer:
			walk_sounds.append(child)

func _process(delta):
	if not is_instance_valid(parent_body): return
	
	if parent_body.velocity.length() > 1.0 and not parent_body.is_dead:
		step_timer -= delta
		if step_timer <= 0.0:
			step_timer = step_interval
			play_random_step()
	else:
		step_timer = 0.0

func play_random_step():
	if walk_sounds.size() > 0:
		var random_sound = walk_sounds.pick_random()
		random_sound.pitch_scale = randf_range(0.9, 1.1)
		random_sound.play()
