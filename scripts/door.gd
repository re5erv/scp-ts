extends StaticBody2D

@export var button_scene: PackedScene
@export var is_closed: bool = true
@export var extended_range: float = 200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var spawned_button = null
var player_ref = null

func _ready():
	if button_scene:
		spawned_button = button_scene.instantiate()
		add_child(spawned_button)
		spawned_button.position = Vector2.ZERO
		spawned_button.rotation = -rotation 
		spawned_button.z_index = 10
		
		spawned_button.is_indicator = true
		spawned_button.hold_time_needed = 0.0
		
		var label_node = spawned_button.get_node("AnimatedSprite2D/Label")
		if label_node:
			label_node.text = "Дверь"
			spawned_button.action_name = "Дверь"
		
		spawned_button.show()
		
	update_visuals()

func _process(_delta):
	if not is_instance_valid(player_ref) or not player_ref.is_inside_tree():
		player_ref = get_tree().get_first_node_in_group("player")
		
	if is_instance_valid(player_ref) and is_instance_valid(spawned_button):
		if spawned_button == player_ref.current_button:
			player_ref.current_interact_range = extended_range
		elif player_ref.current_button == null or player_ref.current_button.action_name != "Дверь":
			player_ref.current_interact_range = player_ref.base_interact_range

func on_button_pressed(_action_name):
	toggle_door()

func toggle_door():
	is_closed = not is_closed
	update_visuals()
	
	if is_instance_valid(spawned_button) and spawned_button.has_method("update_progress"):
		spawned_button.update_progress(1.0)
		await get_tree().create_timer(0.3).timeout
		if is_instance_valid(spawned_button):
			spawned_button.update_progress(0.0)

func update_visuals():
	if is_instance_valid(sprite):
		if is_closed:
			sprite.play("closed")
			collision.disabled = false
		else:
			sprite.play("opened")
			collision.disabled = true
