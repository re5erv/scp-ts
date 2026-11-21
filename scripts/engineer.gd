extends CharacterBody2D

@export var move_speed = 175.0
@export var stop_distance = 8.0

@onready var Torso_sprite = $Torso
@onready var Legs_sprite = $Torso/Legs

func _ready():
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

	update_animations()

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
