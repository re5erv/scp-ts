extends CanvasLayer

@onready var health_bar: ProgressBar = $VBoxContainer/Health/ProgressBar
@onready var gas_bar: ProgressBar = $VBoxContainer/Gas/ProgressBar
@onready var tools_bar: ProgressBar = $VBoxContainer/Tools/ProgressBar

@onready var time_label: Label = $TimerPanel/TimeLabel
@onready var ticker_label: Label = $TickerPanel/TickerLabel

var time_left = 600.0
var is_active = true
var ticker_speed = 150.0
var is_moving = false
var idle_text = "   ●   "

func _ready():
	health_bar.modulate = Color(1.0, 0.5, 0.0)
	gas_bar.modulate = Color(0.2, 0.8, 0.2)
	tools_bar.modulate = Color(0.7, 0.7, 0.7)
	
	await get_tree().process_frame
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		bind_stats(player)
	else:
		print("HUD: Игрок не найден при старте!")
	
	await get_tree().create_timer(5.0).timeout
	if not is_moving:
		start_idle_ticker()

func start_idle_ticker():
	ticker_label.text = idle_text
	ticker_label.position.x = 1152.0
	ticker_label.visible = true
	is_moving = true

func bind_stats(stats):
	if stats.health_changed.is_connected(_on_health_changed):
		return
		
	health_bar.max_value = stats.max_health
	health_bar.value = stats.current_health
	gas_bar.max_value = stats.max_gas
	gas_bar.value = stats.current_gas
	tools_bar.max_value = stats.max_tools
	tools_bar.value = stats.current_tools

	stats.health_changed.connect(_on_health_changed)
	stats.gas_changed.connect(_on_gas_changed)
	stats.tools_changed.connect(_on_tools_changed)
	stats.died.connect(_on_died)

func _on_health_changed(current, _max_value):
	health_bar.value = current

func _on_gas_changed(current, _max_value):
	gas_bar.value = current

func _on_tools_changed(current, _max_value):
	tools_bar.value = current

func _on_died():
	print("Game Over")
	is_active = false

func _on_evacuation():
	var player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player) and player.is_dead: return
	var end_scene = get_tree().get_first_node_in_group("end_scene")
	if is_instance_valid(end_scene):
		end_scene.show_end(true)

func _process(delta):
	if not is_active: return
	
	time_left -= delta
	if time_left <= 0:
		time_left = 0
		is_active = false
		_on_evacuation()
		return
		
	var minutes = int(time_left) / 60
	var seconds = int(time_left) % 60
	time_label.text = "%02d:%02d" % [minutes, seconds]
	
	if time_left < 60.0:
		time_label.modulate = Color(1, 0, 0) if int(time_left) % 2 == 0 else Color(1, 1, 1)
	else:
		time_label.modulate = Color(1, 1, 1)
	
	if is_moving and ticker_label.visible:
		ticker_label.position.x -= ticker_speed * delta
		
		if ticker_label.position.x + ticker_label.size.x < 0:
			if ticker_label.text == idle_text:
				ticker_label.position.x = 1152.0
			else:
				ticker_label.visible = false
				is_moving = false
				start_idle_ticker()

# НОВАЯ ФУНКЦИЯ БЕЗ ОЖИДАНИЯ
func show_news(msg: String):
	is_moving = false # Мгновенно останавливаем предыдущую строку
	ticker_label.text = msg # Мгновенно меняем текст
	ticker_label.position.x = 1152.0 # Мгновенно телепортируем
	ticker_label.visible = true
	is_moving = true
