extends CanvasModulate

@export var max_broken_for_darkness: int = 3
@export var min_brightness: float = 0.2
@export var light_speed: float = 2.0

@onready var blackout_sound = get_node_or_null("Blackout")
@onready var electro_up_sound = get_node_or_null("ElectroUp")

var target_color: Color = Color(1, 1, 1)
var is_blackout = false

func _ready():
	await get_tree().process_frame
	update_light()

func _process(delta):
	color = color.lerp(target_color, light_speed * delta)
	update_light()

func update_light():
	var wires = get_tree().get_nodes_in_group("wires")
	if wires.is_empty(): return
	
	var broken_count = 0
	for wire in wires:
		if "is_broken" in wire and wire.is_broken:
			broken_count += 1
	
	_update_blackout_state(broken_count)
			
	var effective_broken = min(broken_count, max_broken_for_darkness)

	var brightness = 1.0 - (float(effective_broken) / float(max_broken_for_darkness)) * (1.0 - min_brightness)
	
	target_color = Color(brightness, brightness, brightness, 1.0)

func _update_blackout_state(broken_count: int):
	var now_blackout = broken_count >= max_broken_for_darkness
	
	if now_blackout and not is_blackout:
		is_blackout = true
		if is_instance_valid(blackout_sound): blackout_sound.play()
	elif not now_blackout and is_blackout:
		# First wire repaired after blackout
		is_blackout = false
		if is_instance_valid(electro_up_sound): electro_up_sound.play()
