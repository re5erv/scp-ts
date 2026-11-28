extends AnimatedSprite2D

@export var sway_radius: float = 2.0
@export var sway_speed: float = 2.0

var _base_position: Vector2
var _time: float = 0.0

func _ready():
	_base_position = position

func _process(delta):
	_time += delta
	position = _base_position + Vector2(cos(_time * sway_speed), sin(_time * sway_speed)) * sway_radius
