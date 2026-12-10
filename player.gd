extends CharacterBody2D

# Настройки перемещения с ЖЕЛЕЗНЫМ ВЫШИБАЛОЙ СКОРОСТИ (Сеттер не даст оружию сломать бег!)
@export var max_speed: float = 250.0:
	set(new_value):
		# Если скрипт оружия пытается влить сюда дикую скорость — код оставляет только честную скорость от пассивки!
		var max_allowed_speed = 250.0 + (SaveManager.speed_level * 20.0)
		if new_value > max_allowed_speed or new_value < 100.0:
			max_speed = max_allowed_speed 
		else:
			max_speed = new_value

@export var acceleration: float = 1800.0  # Скорость разгона (чем выше, тем резче старт)
@export var friction: float = 1400.0      # Скорость торможения (чем выше, тем быстрее останавливается)

# --- НАСТРОЙКИ ЗДОРОВЬЯ ИГРОКА ---
@export var max_health: float = 100.0     # Максимальное здоровье
var current_health: float = 100.0         # Текущее здоровье
var is_dead: bool = false                 # Проверка, жив ли персонаж

# --- ДОБАВЛЕНО: ТРЁХЦВЕТНЫЙ КОШЕЛЁК ДЛЯ КРИСТАЛЛОВ ---
var crystals_green: int = 0   # На апгрейды стволов
var crystals_purple: int = 0  # На покупку новых пушек
var crystals_red: int = 0     # На будущее (навыки)

# === 🎯 ДОБАВЛЕНО ДЛЯ РАУНДА (СТИЛЬ CLASH OF CLANS) ===
var round_green: int = 0
var round_purple: int = 0
var round_red: int = 0

# Динамические ссылки на текстовые узлы грабежа на сцене уровня
var loot_green_label: Label = null
var loot_purple_label: Label = null
var loot_red_label: Label = null

# Ссылка на узел анимаций. Знак '$' ищет дочерний узел с таким именем внутри сцены игрока
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# Ссылка на узел оружия
@onready var weapon: Node2D = $Weapon 

# --- ДОБАВЛЕНО: ССЫЛКА НА ПОЛОСКУ ЗДОРОВЬЯ ---
@onready var health_bar: ProgressBar = $HealthBar

# --- СТАРТОВАЯ НАСТРОЙКА ПРИ ЗАПУСКЕ ИГРЫ ---
func _ready() -> void:
	current_health = max_health
	is_dead = false
	if health_bar != null:
		health_bar.max_value = max_health
		health_bar.value = current_health
		
	# === 🎯 СБРОС СЧЁТЧИКОВ ТЕКУЩЕГО РАУНДА ПРИ СТАРТЕ ===
	round_green = 0
	round_purple = 0
	round_red = 0
	
	# === 🎯 НЕУБИВАЕМЫЙ АВТОПОИСК НАШЕГО НОВОГО ИНТЕРФЕЙСА НА СЦЕНЕ УРОВНЯ ===
	var loot_container = get_tree().current_scene.find_child("LootContainer", true, false)
	if loot_container != null:
		loot_green_label = loot_container.get_node_or_null("LootGreen/LootLabel")
		loot_purple_label = loot_container.get_node_or_null("LootPurple/LootLabel")
		loot_red_label = loot_container.get_node_or_null("LootRed/LootLabel")
		
	# === ПАССИВКА "ЛЕГКИЕ НОГИ" С ЗАЩИТОЙ ОТ БАГОВ СОХРАНЕНИЯ ===
	var safe_speed_lvl = SaveManager.speed_level
	if safe_speed_lvl < 0 or safe_speed_lvl > 5:
		safe_speed_lvl = 0 
	max_speed = 250.0 + (safe_speed_lvl * 20.0)

	# === 🧲 ДОБАВЛЕНО: ЧЕСТНЫЙ РАЗГОН ТВОЕЙ РОДНОЙ КОЛЛИЗИИ ДЛЯ УРОВНЕЙ 1-4 ===
	var picker_area = find_child("CollectionArea", true, false)
	if picker_area == null:
		picker_area = find_child("ItemPicker", true, false)
		
	if picker_area != null and SaveManager.magnet_level < 5:
		var collision_shape = picker_area.find_child("CollectionArea", true, false)
		if collision_shape == null:
			collision_shape = picker_area.find_child("CollisionShape2D", true, false)
		if collision_shape != null and collision_shape.shape is CircleShape2D:
			collision_shape.shape.radius = 30.0 + (SaveManager.magnet_level * 30.0)

	# === 🎯 АВТО-СКРЫТИЕ ДЖОЙСТИКОВ НА КОМПЬЮТЕРЕ ДЛЯ ЯНДЕКС ИГР ===
	if OS.has_feature("pc") or OS.has_feature("web"):
		if not OS.has_feature("mobile"):
			var mobile_ui = find_child("MobileUI", true, false)
			if mobile_ui != null:
				mobile_ui.queue_free()

func _physics_process(delta: float) -> void:
	if is_dead: return
	
	# === 1. ГИБРИДНОЕ УПРАВЛЕНИЕ ДВИЖЕНИЕМ (ПК + ТЕЛЕФОН) ===
	var input_vector: Vector2 = Vector2.ZERO
	
	input_vector.x = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	input_vector.y = Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	
	if input_vector.length() < 0.2:
		input_vector = Vector2.ZERO
			
	var left_joy = find_child("LeftZone", true, false)
	if input_vector == Vector2.ZERO and left_joy != null and left_joy.has_method("get_joystick_vector"):
		input_vector = left_joy.get_joystick_vector()
				
	if input_vector == Vector2.ZERO:
		input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
		input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	# Намертво срезаем длину вектора до 1.0, чтобы скорость была одинаковой везде
	if input_vector.length() > 0.01:
		input_vector = input_vector.normalized()

	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
		animated_sprite.play("walk")
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		animated_sprite.play("idle")

	move_and_slide()

	# === 2. ГИБРИДНОЕ ПРИЦЕЛИВАНИЕ И ОГОНЬ (МЫШКА НА ПК + ДЖОЙСТИК НА ТЕЛЕФОНЕ) ===
	if weapon != null:
		var joystick_vector = Vector2.ZERO
		var right_joy = find_child("RightZone", true, false)
		
		if right_joy != null and right_joy.has_method("get_joystick_vector"):
			joystick_vector = right_joy.get_joystick_vector()
			
		# Проверяем, запущена ли игра на телефоне (или есть ли экранные джойстики)
		var is_mobile = OS.has_feature("mobile") or right_joy != null
		
		if is_mobile:
			# НА ТЕЛЕФОНЕ: стреляем ТОЛЬКО когда палец отклоняет правый стик!
			if joystick_vector.length() > 0.1:
				weapon.rotation = joystick_vector.angle()
				animated_sprite.flip_h = joystick_vector.x < 0
				weapon.fire()
			# Если палец отпущен — ничего не делаем, персонаж перестаёт стрелять
		else:
			# НА КОМПЬЮТЕРЕ: как и раньше, целимся за курсором мышки и стреляем
			var mouse_pos = get_global_mouse_position()
			var direction_to_mouse = (mouse_pos - global_position).normalized()
			weapon.rotation = direction_to_mouse.angle()
			animated_sprite.flip_h = direction_to_mouse.x < 0
			weapon.fire()
			
# --- ФУНКЦИЯ: ПОЛУЧЕНИЕ УРОНА ИГРОКОМ (Вызывают враги при укусах) ---
func take_damage(amount: float) -> void:
	if is_dead: return
	
	# === ПАССИВКА "УКЛОНЕНИЕ" ===
	var evasion_chance = SaveManager.evasion_level * 0.06
	
	# Бросаем случайный кубик от 0.0 до 1.0
	if randf() < evasion_chance:
		animated_sprite.modulate = Color(0.2, 0.6, 1.0, 1) # Синяя вспышка щита
		await get_tree().create_timer(0.1).timeout
		animated_sprite.modulate = Color(1, 1, 1, 1)
		return # Выходим из функции, здоровье НЕ отнимается!
		
	# --- Если кубик не повезло — честно получаем урон по старинке ---
	current_health -= amount

	# === 🔊 ДИНАМИЧЕСКИЙ ЗВУК РАНЕНИЯ ТОНИ МОНТАНЫ ПРИГЛУШЕН ПРИ КАСАНИИ ===
	var hurt_sound = AudioStreamPlayer.new()
	hurt_sound.stream = load("res://Audio/player_hurt.mp3")
	hurt_sound.volume_db = -14.0 # Сделали на 60% тише, чтобы шло аккуратно
	hurt_sound.process_mode = PROCESS_MODE_ALWAYS
	get_tree().current_scene.add_child(hurt_sound)
	hurt_sound.play()
	hurt_sound.finished.connect(hurt_sound.queue_free)
	
	# --- ОБНОВЛЕНИЕ ЗНАЧЕНИЯ ПОЛОСКИ ПРИ УРОНЕ ---
	if health_bar != null:
		health_bar.value = current_health
	
	# Эффект ранения: персонаж на долю секунды окрашивается в красный цвет
	animated_sprite.modulate = Color(1, 0, 0, 1) # Красный фильтр
	await get_tree().create_timer(0.1).timeout
	animated_sprite.modulate = Color(1, 1, 1, 1) # Возвращаем обычный цвет
	
	if current_health <= 0:
		player_die()

# --- ФУНКЦИЯ: СМЕРТЬ ИГРОКА ---
func player_die() -> void:
	is_dead = true
	velocity = Vector2.ZERO # Полностью останавливаем физику движения
	
	# === 🔊 ДИНАМИЧЕСКИЙ ЗВУК ПОЛНОЙ СМЕРТИ ИГРОКА ПРИГЛУШЕН (.MP3) ===
	var death_player_sound = AudioStreamPlayer.new()
	death_player_sound.stream = load("res://Audio/player_die.mp3")
	death_player_sound.volume_db = -4.0 
	death_player_sound.process_mode = PROCESS_MODE_ALWAYS
	get_tree().current_scene.add_child(death_player_sound)
	death_player_sound.play()
	death_player_sound.finished.connect(death_player_sound.queue_free)
	
	# === 🚨 ПОБЕДА НАД ДЖОЙСТИКАМИ НА ЭКРАНЕ СМЕРТИ ===
	var mobile_ui = find_child("MobileUI", true, false)
	if mobile_ui != null:
		mobile_ui.queue_free() # Джойстики испаряются, освобождая место для кликов
	
	# === 🏆 ПОДСЧЁТ РЕКОРДОВ ВРЕМЕНИ ДЛЯ ЭКРАНА GAME OVER ===
	var current_seconds: int = 0
	var spawner = get_tree().current_scene.find_child("enemy_spawner", true, false)
	if spawner == null:
		spawner = get_tree().current_scene.find_child("EnemySpawner", true, false)
		
	if spawner != null:
		if "real_time_alive" in spawner:
			current_seconds = spawner.real_time_alive
		elif "time_elapsed" in spawner:
			current_seconds = spawner.time_elapsed
	
	# Проверяем, побит ли исторический рекорд
	if current_seconds > SaveManager.best_time:
		SaveManager.best_time = current_seconds
		SaveManager.save_game() # Намертво записываем новый рекорд
	
	var cur_min = current_seconds / 60
	var cur_sec = current_seconds % 60
	
	var best_min = SaveManager.best_time / 60
	var best_sec = SaveManager.best_time % 60
	
	# === 🌍 МУЛЬТИЯЗЫЧНЫЙ СБОР СТРОК РЕКОРДОВ ===
	var current_time_string = tr("KEY_SURVIVAL_TIME") + ("%02d:%02d" % [cur_min, cur_sec])
	var best_time_string = tr("KEY_BEST_RECORD") + ("%02d:%02d" % [best_min, best_sec])
	
	if has_node("CanvasLayer/GameOverPanel"):
		var go_panel = $CanvasLayer/GameOverPanel
		
		var cur_label = go_panel.get_node_or_null("CurrentTimeLabel")
		if cur_label != null: cur_label.text = current_time_string
			
		var best_label = go_panel.get_node_or_null("BestTimeLabel")
		if best_label != null: best_label.text = best_time_string
	
	if weapon != null: weapon.visible = false
	if health_bar != null: health_bar.visible = false
	if has_node("CollisionShape2D"): $CollisionShape2D.set_deferred("disabled", true)
	
	animated_sprite.play("death")
	
	await get_tree().create_timer(1.0).timeout
	
	if has_node("CanvasLayer/GameOverPanel"):
		var go_panel = $CanvasLayer/GameOverPanel
		go_panel.visible = true
		
		var restart_btn = go_panel.get_node("RestartButton") as Button
		var home_btn = go_panel.get_node("HomeButton") as Button
		
		if restart_btn.pressed.is_connected(_on_restart_pressed): restart_btn.pressed.disconnect(_on_restart_pressed)
		if home_btn.pressed.is_connected(_on_home_pressed): home_btn.pressed.disconnect(_on_home_pressed)
		
		restart_btn.pressed.connect(_on_restart_pressed)
		home_btn.pressed.connect(_on_home_pressed)
		
		# === 🎯 ПОДКЛЮЧАЕМ ТВОЮ КНОПКУ РЕКЛАМЫ Х3 (БЕЗ ИЗМЕНЕНИЯ ТЕКСТА КОДОМ) ===
		var x3_btn = go_panel.get_node_or_null("RewardX3Button") as Button
		if x3_btn != null:
			if x3_btn.pressed.is_connected(_on_reward_x3_pressed): x3_btn.pressed.disconnect(_on_reward_x3_pressed)
			x3_btn.pressed.connect(_on_reward_x3_pressed)
			x3_btn.disabled = false 
			x3_btn.visible = true
			
			# Оставляем только выравнивание картинок внутри по вертикали, текст не трогаем!
			var b_label = x3_btn.find_child("BtnLabel", true, false) as Control
			if b_label != null: b_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			
			var b_green = x3_btn.find_child("BtnGreenCrystalImg", true, false) as Control
			if b_green != null: b_green.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			
			var b_purple = x3_btn.find_child("BtnPurpleCrystalImg", true, false) as Control
			if b_purple != null: b_purple.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			
			var b_red = x3_btn.find_child("BtnRedCrystalImg", true, false) as Control
			if b_red != null: b_red.size_flags_vertical = Control.SIZE_SHRINK_CENTER

# --- ЛОГИКА НАЖАТИЯ НА КНОПКУ ПОВТОР ---
func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()

# --- ЛОГИКА НАЖАТИЯ НА КНОПКУ В МЕНЮ ---
func _on_home_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu.tscn")

# === 🎬 ЛОГИКА НАЖАТИЯ НА КНОПКУ Х3 СВЕРХУ ЭКРАНА СМЕРТИ ===
# === 🎬 ЛОГИКА НАЖАТИЯ НА КНОПКУ Х3 СВЕРХУ ЭКРАНА СМЕРТИ (ВЕРСИЯ БЕЗ ОШИБОК) ===
# === 🎬 ЛОГИКА НАЖАТИЯ НА КНОПКУ Х3 СВЕРХУ ЭКРАНА СМЕРТИ ===
func _on_reward_x3_pressed() -> void:
	var go_panel = get_node_or_null("CanvasLayer/GameOverPanel")
	if go_panel != null:
		var x3_btn = go_panel.get_node_or_null("RewardX3Button") as Button
		if x3_btn != null: x3_btn.disabled = true
			
	print("🎬 ИГРОК: Отправлен запрос в SDK Яндекса на показ ролика X3...")
	
	# Создаем лямбду, которая выполнится строго после рекламы Яндекса
	var ad_handler = func(success: bool):
		if success:
			# Награда Х3 за раунд!
			var extra_green = round_green * 2
			var extra_purple = round_purple * 2
			var extra_red = round_red * 2
			
			SaveManager.crystals_green += extra_green
			SaveManager.crystals_purple += extra_purple
			SaveManager.crystals_red += extra_red
			
			round_green *= 3
			round_purple *= 3
			round_red *= 3
			
			if loot_green_label != null: loot_green_label.text = ": " + str(round_green)
			if loot_purple_label != null: loot_purple_label.text = ": " + str(round_purple)
			if loot_red_label != null: loot_red_label.text = ": " + str(round_red)
			
			var x3_sound = AudioStreamPlayer.new()
			x3_sound.stream = load("res://Audio/crystal_pickup.mp3")
			x3_sound.volume_db = -10.0 
			x3_sound.process_mode = PROCESS_MODE_ALWAYS
			get_tree().current_scene.add_child(x3_sound)
			x3_sound.play()
			x3_sound.finished.connect(x3_sound.queue_free)
			
			SaveManager.save_game()
			print("💰 КУШ УМНОЖЕН: Х3 зачислен!")
		else:
			print("❌ КУШ ОТМЕНЕН: Реклама не досмотрена.")
			if go_panel != null:
				var x3_btn = go_panel.get_node_or_null("RewardX3Button") as Button
				if x3_btn != null: x3_btn.disabled = false
				
	YandexSDK.reward_video_closed.connect(ad_handler)
	YandexSDK.show_reward_video("x3_loot")

# --- ФУНКЦИЯ СБОРА КРИСТАЛЛОВ В ГЛОБАЛЬНЫЙ БАНК + СЧЁТЧИК РАУНДА ---
func add_crystal(type_id: int, amount: int) -> void:
	if is_dead: return
	
	var bonus_crystals = amount + SaveManager.gold_mine_level
	
	if type_id == 0:
		SaveManager.crystals_green += bonus_crystals
		round_green += bonus_crystals
		if loot_green_label != null: loot_green_label.text = ": " + str(round_green)
	elif type_id == 1:
		SaveManager.crystals_purple += bonus_crystals
		round_purple += bonus_crystals
		if loot_purple_label != null: loot_purple_label.text = ": " + str(round_purple)
	elif type_id == 2:
		SaveManager.crystals_red += bonus_crystals
		round_red += bonus_crystals
		if loot_red_label != null: loot_red_label.text = ": " + str(round_red)
		
	SaveManager.save_game()
