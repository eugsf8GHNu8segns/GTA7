extends Node2D

# Сюда в инспекторе мы перетащим сцену нашего универсального врага
@export var enemy_scene: PackedScene

var player: Node2D = null
var time_elapsed: int = 0 # Счётчик секунд с начала игры (для логики волн и читов)

# === 🕒 ДОБАВЛЕНО: ЧЕСТНЫЙ СЧЁТЧИК ЖИЗНИ ДЛЯ РЕКОРДОВ ===
var real_time_alive: int = 0 

# --- ДОБАВЛЕНО ДЛЯ ХАРДКОРА ---
var difficulty_tier: int = 0 # Уровень угрозы (растет каждые 30 секунд)

func _ready() -> void:
	# Находим игрока на карте, чтобы спавнить врагов вокруг него
	player = get_tree().current_scene.find_child("Player")
	
	# === 🔧 ИСПРАВЛЕННЫЙ ЧИТ: СТАРТ С 10 УРОВНЯ СЛОЖНОСТИ ===
	if SaveManager.cheat_start_level_10:
		# Перематываем уровень угрозы на 10-й тир (в коде это 9, так как тиры с нуля)
		difficulty_tier = 9
		# Перематываем время на 4.5 минуты вперёд, чтобы разблокировать красных зомби и мышей
		time_elapsed = 270
		
		# Сразу кодом дико ускоряем время спавна врагов под 10-й левел ада
		if has_node("SpawnTimer"):
			# Уменьшаем время ожидания спавнера за каждые пройденные 9 шагов сложности
			$SpawnTimer.wait_time = max(0.15, $SpawnTimer.wait_time - (0.15 * 9))
		
		# Мгновенно обновляем интерфейс, чтобы на экране сразу горел правильный 10 уровень!
		var info_text = "СЛОЖНОСТЬ: 10 | ДО СЛЕДУЮЩЕЙ: 30с"
		SaveManager.difficulty_updated.emit(info_text)
		
		print("🚀 ЧИТ РАБОТАЕТ НА 100%: Включен 10-й уровень сложности, время перемотано на ", time_elapsed, "с!")

# 1. ТАЙМЕР ИГРЫ (срабатывает КАЖДУЮ СЕКУНДУ)
func _on_game_timer_timeout() -> void:
	if player != null and player.get("is_dead") == true:
		return # Если игрок умер, время останавливаем
		
	time_elapsed += 1
	
	# === НАРАЩИВАЕМ ЧЕСТНОЕ ВРЕМЯ ВЫЖИВАНИЯ (СЧИТАЕТ С НУЛЯ БЕЗ ЧИТОВ) ===
	real_time_alive += 1
	
	# 1. Считаем хардкорную математику времени прямо тут
	var seconds_left = 30 - (time_elapsed % 30)
	var current_level = difficulty_tier + 1
	
	# === 🌍 МУЛЬТИЯЗЫЧНАЯ СБОРКА СТРОКИ СЛОЖНОСТИ ДЛЯ ЯНДЕКСА ===
	var time_suffix = "с" # По умолчанию русская "с"
	
	# Если у игрока в браузере включен английский (en) или турецкий (tr), меняем на английскую "s"
	if TranslationServer.get_locale() == "en" or TranslationServer.get_locale() == "tr":
		time_suffix = "s"
		
	# Собираем монолитную строку из переведенных ключей и живых цифр
	var info_text = tr("KEY_DIFFICULTY") + str(current_level) + tr("KEY_NEXT_WAVE") + str(seconds_left) + time_suffix
	
	# 2. Выстреливаем готовым переведенным текстом в глобальный беспроводной сигнал!
	SaveManager.difficulty_updated.emit(info_text)
	
	# === ЛОГИКА УСЛОЖНЕНИЯ КАЖДЫЕ 30 СЕКУНД ===
	if time_elapsed % 30 == 0:
		difficulty_tier += 1
		
		if $SpawnTimer.wait_time > 0.15:
			$SpawnTimer.wait_time = max(0.15, $SpawnTimer.wait_time - 0.15)
			
		print("🔥 СЛОЖНОСТЬ УВЕЛИЧЕНА! Уровень угрозы: ", difficulty_tier)

# 2. ТАЙМЕР СПАВНА (срабатывает и создаёт врага)
func _on_spawn_timer_timeout() -> void:
	# Если игрока нет на карте или он мертв — врагов больше не создаем
	if player == null or player.get("is_dead") == true:
		return
		
	if enemy_scene == null:
		return

	# Создаем новый экземпляр врага из сцены
	var new_enemy = enemy_scene.instantiate()
	
	# --- СЛОЖНАЯ МАТЕМАТИКА СПАВНА ЗА ЭКРАНОМ ---
	var random_angle = randf_range(0, 2 * PI)
	var spawn_distance = 850.0
	
	# Вычисляем финальную позицию врага на карте
	var spawn_position = player.global_position + Vector2(cos(random_angle), sin(random_angle)) * spawn_distance
	new_enemy.global_position = spawn_position
	
	# Добавляем врага на общую карту игры
	get_tree().current_scene.add_child(new_enemy)
	
	# --- ОПРЕДЕЛЯЕМ ТИП ВРАГА ПО ВРЕМЕНИ МАТЧА ---
	var chosen_type: int = 0
	var rand_roll = randf() # Выдает случайное число от 0.0 до 1.0
	
	if time_elapsed < 30:
		# Первые 30 секунд: ТОЛЬКО зеленые зомби (Тип 0)
		chosen_type = 0
		
	elif time_elapsed >= 30 and time_elapsed < 60:
		# От 30 до 60 секунд: 70% зеленые, 30% фиолетовые (Тип 1)
		if rand_roll < 0.3:
			chosen_type = 1
		else:
			chosen_type = 0
			
	elif time_elapsed >= 60 and time_elapsed < 120:
		# От 1 до 2 минут: подмешиваем летучих мышей (Тип 3)
		if rand_roll < 0.2:
			chosen_type = 3 # Летучая мышь
		elif rand_roll >= 0.2 and rand_roll < 0.5:
			chosen_type = 1 # Фиолетовый зомби
		else:
			chosen_type = 0 # Зеленый зомби
			
	else:
		# После 2 минут игры: на карту выходят тяжелые красные зомби-танки (Тип 2)
		if rand_roll < 0.15:
			chosen_type = 2 # Красный танк
		elif rand_roll >= 0.15 and rand_roll < 0.35:
			chosen_type = 3 # Мышь
		elif rand_roll >= 0.35 and rand_roll < 0.65:
			chosen_type = 1 # Фиолетовый
		else:
			chosen_type = 0 # Зеленый

	# Приказываем созданному врагу включить нужные характеристики и анимации
	if new_enemy.has_method("set_enemy_type"):
		new_enemy.set_enemy_type(chosen_type)
		
		# --- ДОБАВЛЕНО DЛЯ ХАРДКОРА: РАЗГОНЯЕМ СКОРОСТЬ КАЖДОМУ НОВОМУ ВРАГУ ---
		if "speed" in new_enemy:
			new_enemy.speed += difficulty_tier * 25.0
