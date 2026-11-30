extends StaticBody2D

@export var open_time: float = 1.5
@export var door_sound: AudioStreamPlayer2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	if is_instance_valid(sprite):
		sprite.play("closed")

func play_door_event():
	if not is_instance_valid(sprite): return
	
	sprite.play("opened")
	if is_instance_valid(door_sound):
		door_sound.play()
		
	await get_tree().create_timer(open_time).timeout
	
	if is_instance_valid(sprite):
		sprite.play("closed")
