extends Area2D

# Загружаем в инспекторе 3 твоих textures кристаллов (Зеленый, Фиолетовый, Красный)
@export var crystal_textures: Array[Texture2D] = []

@onready var sprite: Sprite2D = $CrystalSprite

var crystal_type: int = 0 # 0 - зеленый, 1 - фиолетовый, 2 - красный

# === 🔥 ДОБАВЛЕНО ДЛЯ КРАСИВОГО ПОЛЁТА ===
var is_flying: bool = false   # Включен ли режим полёта к Тони
var fly_speed: float = 150.0  # Стартовая скорость полёта кристалла
const FLY_ACCELERATION: float = 1100.0 # Скорость ускорения камушка в воздухе

# === 🚨 ЖЕЛЕЗНЫЙ ПРЕДОХРАНИТЕЛЬ ОТ ДУБЛИРОВАНИЯ КРИСТАЛЛОВ 🚨 ===
var is_collected: bool = false # Защищает от повторного зачисления награды за один кадр

func _ready() -> void:
	# Подключаем сигнал для обычного подбора впритык (базовый уровень 0)
	body_entered.connect(_on_body_entered)
	
	# === 🧲 МАГНИТ ДЛЯ 5-ГО УРОВНЯ (Включаем полёт сразу со старта из тумана войны) ===
	if SaveManager.magnet_level >= 5:
		await get_tree().process_frame
		is_flying = true
		# На 5-м уровне делаем скорость бешеной, чтобы они летели незаметно за экраном!
		fly_speed = 1200.0 
		return
		
	# Таймер исчезновения камушка (через 15 сек начинает мигать)
	get_tree().create_timer(15.0).timeout.connect(_start_blinking)

func _process(delta: float) -> void:
	# Защита: если камень уже зачислен, полностью останавливаем этот скрипт
	if is_collected or not is_inside_tree(): return
	
	var live_player = get_tree().current_scene.find_child("Player")
	if live_player == null or live_player.get("is_dead") == true:
		return
		
	# === 🚀 ЛОГИКА КРАСИВОГО ПЛАВНОГО ПОЛЁТА К ТОНИ МОНТАНЕ ===
	if is_flying:
		# Наращиваем скорость каждую секунду, чтобы кристалл летел с ускорением!
		fly_speed += FLY_ACCELERATION * delta
		
		# Вычисляем направление полёта строго в центр игрока
		var direction = (live_player.global_position - global_position).normalized()
		global_position += direction * fly_speed * delta
		
		# Как только кристалл долетел вплотную к Тони (меньше 15 пикселей) — сочно забираем его!
		var dist_to_player = global_position.distance_to(live_player.global_position)
		if dist_to_player <= 15.0 and not is_collected:
			_collect_crystal_now()
		return # Если летим, код проверки радиуса ниже выполнять не нужно
		
	# === 🧲 ЧЕК РАДИУСА ДЛЯ ВКЛЮЧЕНИЯ ПОЛЁТА НА УРОВНЯХ 1-4 ===
	if SaveManager.magnet_level > 0 and SaveManager.magnet_level < 5:
		var distance = global_position.distance_to(live_player.global_position)
		
		# Радиусы активации магнита, как мы настроили ранее
		var target_radius = 0.0
		if SaveManager.magnet_level == 1: target_radius = 60.0
		elif SaveManager.magnet_level == 2: target_radius = 120.0
		elif SaveManager.magnet_level == 3: target_radius = 200.0
		elif SaveManager.magnet_level == 4: target_radius = 350.0
		
		# Если игрок подошел на дистанцию — включаем полёт!
		if distance <= target_radius:
			is_flying = true

# Внутренняя функция окончательного сбора камушка при касании тела
func _collect_crystal_now() -> void:
	# 🚨 ПРЕДОХРАНИТЕЛЬ: Если этот кристалл УЖЕ успел сработать микросекунду назад — выходим нахрен!
	if is_collected: return
	is_collected = true # Намертво блокируем повторные зачисления!
	
	var live_player = get_tree().current_scene.find_child("Player")
	if live_player != null and live_player.has_method("add_crystal"):
		live_player.add_crystal(crystal_type, 1)
		
		# Воспроизводим твой родной сочный звук подбора
		var pickup_sound = AudioStreamPlayer.new()
		pickup_sound.stream = load("res://Audio/crystal_pickup.mp3")
		pickup_sound.volume_db = -24.0
		pickup_sound.process_mode = PROCESS_MODE_ALWAYS
		get_tree().current_scene.add_child(pickup_sound)
		pickup_sound.play()
		pickup_sound.finished.connect(pickup_sound.queue_free)
		
		queue_free()

# Эту функцию вызывает зомби в момент смерти, передавая тип кристалла
# Эту функцию вызывает зомби в момент смерти, передавая тип кристалла
func init_crystal(type_id: int) -> void:
	crystal_type = type_id
	
	# === 🎯 ЖЕЛЕЗОБЕТОННАЯ ЗАЩИТА ОТ ВЫЛЕТА ИГРЫ ===
	# Если спрайт еще не успел создаться в памяти (равен null),
	# мы ждем, пока узел полностью появится на сцене Андроида
	if sprite == null:
		await ready
	
	# Теперь, когда спрайт железно существует, меняем картинку без вылетов!
	if type_id >= 0 and type_id < crystal_textures.size() and sprite != null:
		sprite.texture = crystal_textures[type_id]

func _on_body_entered(body: Node2D) -> void:
	# Обычный сбор в упор на уровне 0
	if body.name == "Player" and not is_flying and not is_collected:
		_collect_crystal_now()

func _start_blinking() -> void:
	if not is_inside_tree() or is_flying or is_collected: return
	for i in range(10):
		if not is_inside_tree() or is_flying or is_collected: return
		modulate.a = 0.2
		await get_tree().create_timer(0.25).timeout
		if not is_inside_tree() or is_flying or is_collected: return
		modulate.a = 1.0
		await get_tree().create_timer(0.25).timeout
	if is_inside_tree() and not is_flying and not is_collected:
		queue_free()
