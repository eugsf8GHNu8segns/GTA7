extends Area2D

# Эти параметры пушка будет автоматически настраивать при каждом выстреле
var damage: float = 1.0
var speed: float = 600.0

# --- ДОБАВЛЕНО ДЛЯ ПАССИВОК ---
var is_crit: bool = false
var piercing_left: int = 0

func _ready() -> void:
	# Говорим пуле: "Следи, когда ты в кого-то врезаешься"
	body_entered.connect(_on_body_entered)
	
	# === 🔊 ЖЕЛЕЗОБЕТОННЫЙ ЗВУК НА КАЖДЫЙ ВЫЛЕТ ПУЛИ (ПРИГЛУШЕН НА 50%) ===
	var shoot_sound = AudioStreamPlayer.new()
	# Код ищет файл строго по этому пути и с маленькой буквы
	shoot_sound.stream = load("res://Audio/shoot.mp3") 
	
	# === ИЗМЕНЕНО: Выставили -26.0 дБ (на 50% тише предыдущего, идеальный фон) ===
	shoot_sound.volume_db = -26.0 
	
	shoot_sound.process_mode = PROCESS_MODE_ALWAYS
	get_tree().current_scene.add_child(shoot_sound)
	shoot_sound.play()
	shoot_sound.finished.connect(shoot_sound.queue_free) # Чистим память после доигрывания звука
	
	# === 1. ПАССИВКА "ПРОБИТИЕ" ===
	# Задаем пуле количество сквозных проходов строго по уровню из магазина
	piercing_left = SaveManager.piercing_level
	
	# === 2. ПАССИВКА "КРИТЫ" ===
	# Шанс крита: 6% за уровень навыка (макс 30% на 5 уровень)
	var crit_chance = SaveManager.crit_level * 0.06
	if randf() < crit_chance:
		is_crit = true
		damage = damage * 2.0 # Удваиваем урон пули!
		# Визуально подкрашиваем критовую пулю в сочный золотой цвет
		modulate = Color(1.5, 1.2, 0.2, 1.0) 
		# ПРИНТ КРИТА УДАЛЕН ДЛЯ ОПТИМИЗАЦИИ
		
	# === 🔥 ДОБАВЛЕНО ДЛЯ ОПТИМИЗАЦИИ ИГРЫ ===
	# Ровно через 10.0 секунд пуля сама бесследно исчезнет из памяти компьютера!
	get_tree().create_timer(10.0).timeout.connect(queue_free)

# Эту функцию вызывает пушка сразу после создания пули, чтобы передать ей урон и скорость
func setup(p_damage: float, p_speed: float) -> void:
	# Если это был крит, удваиваем переданный пушкой базовый урон
	if is_crit:
		damage = p_damage * 2.0
	else:
		damage = p_damage
	speed = p_speed

func _physics_process(delta: float) -> void:
	# Двигаем пулю вперед по направлению её вращения
	var direction = Vector2.RIGHT.rotated(rotation)
	global_position += direction * speed * delta

# Функция срабатывает, когда пуля врезается в зомби или стену
func _on_body_entered(body: Node2D) -> void:
	# Проверяем, есть ли у объекта ярлык (группа) "enemies"
	if body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		
		# === 3. ОБРАБОТКА ПРОБИТИЯ ===
		if piercing_left > 0:
			piercing_left -= 1
			# ПРИНТ ПРОБИТИЯ УДАЛЕН ДЛЯ ОПТИМИЗАЦИИ
		else:
			# Если заряды пробития кончились (или навык равен 0) — уничтожаем пулю
			queue_free()
