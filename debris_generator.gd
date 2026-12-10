extends Node2D

# Сюда в Инспекторе справа мы загрузим 3 твоих разных ассета камней
@export var stone_textures: Array[Texture2D] = []

# Оптимальные параметры для бесконечного спавна без лагов
const MAX_STONES = 45          # Сколько камушков одновременно должно быть вокруг игрока
const SPAWN_RADIUS = 750.0     # Спавним чуть за границей экрана телефона
const DESPAWN_RADIUS = 950.0   # Расстояние, на котором старые камни сзади стираются

var player: Node2D = null
var process_timer: float = 0.0

func _ready() -> void:
	if stone_textures.size() == 0:
		return
		
	# Ждём долю секунды, чтобы игрок успел точно появиться на карте
	await get_tree().process_frame
	player = get_tree().current_scene.find_child("Player")
	
	# Первоначальный стартовый спавн вокруг Тони Монтаны, чтобы земля не была голой
	if player != null:
		for i in range(MAX_STONES):
			_spawn_single_stone(true) # true означает спавн в случайном радиусе РЯДОМ с игроком
			

func _process(delta: float) -> void:
	if get_tree().paused or player == null or player.get("is_dead") == true:
		return
		
	process_timer += delta
	# Проверяем и доспавниваем ландшафт каждые 0.3 секунды, чтобы не перегружать процессор Андроида
	if process_timer >= 0.3:
		process_timer = 0.0
		
		# Находим все камни, созданные этим генератором
		var active_stones = get_tree().get_nodes_in_group("map_debris_stones")
		
		# 1. ОПТИМИЗАЦИЯ: Удаляем старые камни, от которых Тони убежал далеко
		for stone in active_stones:
			if is_instance_valid(stone):
				var distance = player.global_position.distance_to(stone.global_position)
				if distance > DESPAWN_RADIUS:
					stone.queue_free() # Испаряем камень позади, освобождая ОЗУ Самсунга!
					
		# 2. ПОДСТИЛАЕМ НОВЫЕ КАМНИ ПО ХОДУ ДВИЖЕНИЯ
		if active_stones.size() < MAX_STONES:
			_spawn_single_stone(false) # false означает спавн строго ПЕРЕД игроком за экраном

# Внутренняя функция для ювелирного создания одного камушка
# Внутренняя функция для ювелирного создания одного камушка (БЕЗ СВАЛКИ НА СПАВНЕ)
func _spawn_single_stone(is_start: bool) -> void:
	if player == null or stone_textures.size() == 0:
		return
		
	var new_stone = Sprite2D.new()
	
	# Выбираем случайный ассет из твоего массива
	var random_index = randi() % stone_textures.size()
	new_stone.texture = stone_textures[random_index]
	
	# Вычисляем позицию спавна
	var spawn_pos = Vector2.ZERO
	if is_start:
		# === 🎯 ИСПРАВЛЕНО: Равномерное распределение БЕЗ свалки под ногами ===
		var random_angle = randf_range(0, 2 * PI)
		# Заставляем камни спавниться не ближе 150 пикселей и не дальше границы экрана (750)
		var random_dist = randf_range(150.0, SPAWN_RADIUS)
		spawn_pos = player.global_position + Vector2(cos(random_angle), sin(random_angle)) * random_dist
	else:
		# Во время бега спавним камни СТРОГО за границей видимости экрана, куда бежит игрок
		var random_angle = randf_range(0, 2 * PI)
		spawn_pos = player.global_position + Vector2(cos(random_angle), sin(random_angle)) * SPAWN_RADIUS
		
	new_stone.global_position = spawn_pos
	
	# Выставляем твой идеальный ультра-мелкий масштаб для пиксельной крошки
	var random_scale = randf_range(0.01, 0.03)
	new_stone.scale = Vector2(random_scale, random_scale)
	
	# Насильно поднимаем слой отрисовки, чтобы пол их не перекрыл
	new_stone.z_index = 1
	
	# ЖЕЛЕЗОБЕТОННО закидываем камень в группу, чтобы наш таймер мог их сосчитать и почистить
	new_stone.add_to_group("map_debris_stones")
	
	# Добавляем на карту
	get_tree().current_scene.add_child(new_stone)
