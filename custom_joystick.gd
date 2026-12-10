extends Control

@onready var ring: ColorRect = $Ring
@onready var knob: ColorRect = $Ring/Knob

var touch_id: int = -1
var output_vector: Vector2 = Vector2.ZERO
var max_length: float = 60.0 # Радиус хода стика в пикселях
var deadzone: float = 0.15   # Мёртвая зона (15%), чтобы исключить микро-дрифт при касании

func _ready() -> void:
	visible = false
	process_mode = PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and touch_id == -1 and get_global_rect().has_point(event.position):
			touch_id = event.index
			visible = true
			ring.global_position = event.position - (ring.size / 2)
			_update_joystick(event.position)
		elif not event.pressed and event.index == touch_id:
			_reset_joystick()
			
	elif event is InputEventScreenDrag and event.index == touch_id:
		_update_joystick(event.position)

func _update_joystick(touch_pos: Vector2) -> void:
	var center = ring.global_position + (ring.size / 2)
	var vector = touch_pos - center
	
	if vector.length() > max_length:
		vector = vector.normalized() * max_length
		
	knob.global_position = (center + vector) - (knob.size / 2)
	
	var raw_vector = vector / max_length
	# Если отклонение меньше мёртвой зоны — жёстко обнуляем вектор
	if raw_vector.length() < deadzone:
		output_vector = Vector2.ZERO
	else:
		output_vector = raw_vector

func _reset_joystick() -> void:
	touch_id = -1
	output_vector = Vector2.ZERO
	knob.position = (ring.size / 2) - (knob.size / 2) # Возвращаем стик в центр
	visible = false

# Страховка: если окно потеряло фокус (пришло уведомление, свернули игру), сбрасываем стик
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_joystick()

func get_joystick_vector() -> Vector2:
	# Если джойстик не виден или палец не нажат — гарантированно отдаём ноль
	if not visible or touch_id == -1:
		return Vector2.ZERO
	return output_vector
