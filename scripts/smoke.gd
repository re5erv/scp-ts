extends Area2D

var damage_timer: float = 0.0

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.is_in_smoke = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		body.is_in_smoke = false
