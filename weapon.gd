extends Node2D

# Сюда в инспекторе перетаскиваем сцену Bullet.tscn
@export var bullet_scene: PackedScene

# Сюда in инспекторе загружаем 3 твоих отдельных спрайта оружия
@export var weapon_images: Array[Texture2D] = []

@onready var sprite: Sprite2D = $WeaponSprite
@onready var shoot_timer: Timer = $ShootTimer

# === 🎯 ССЫЛКИ НА ТРИ ОТДЕЛЬНЫХ ДУЛА И ИХ ОГНИ ===
@onready var muzzle_pistol: Marker2D = $MuzzlePistol
@onready var flash_pistol: Sprite2D = $MuzzlePistol/FlashPistol

@onready var muzzle_smg: Marker2D = $MuzzleSMG
@onready var flash_smg: Sprite2D = $MuzzleSMG/FlashSMG

@onready var muzzle_shotgun: Marker2D = $MuzzleShotgun
@onready var flash_shotgun: Sprite2D = $MuzzleShotgun/FlashShotgun

# Временные переменные, которые код сам заполнит под активную пушку
var current_muzzle: Marker2D = null
var current_flash: Sprite2D = null

var current_weapon_index: int = 0
var damage: float = 1.0
var bullet_speed: float = 600.0
var attack_speed: float = 0.5 

func _ready() -> void:
	# Автоматически выдаем оружие, выбранное в магазине
	var active_weapon = SaveManager.equipped_weapon
	set_weapon_type(active_weapon)
	print("--- ОРУЖИЕ В БОЮ ЗАРЯЖЕНО! Тип: ", active_weapon, " ---")

func _process(delta: float) -> void:
	# Физический надежный разворот пушки
	if rotation > PI/2 or rotation < -PI/2:
		scale.y = -1.0   
	else:
		scale.y = 1.0    

# Функция автоматической смены характеристик и привязки к нужному дулу
func set_weapon_type(index: int) -> void:
	if index >= 0 and index < weapon_images.size():
		current_weapon_index = index 
		sprite.texture = weapon_images[index] 
		
		# --- УЧИТЫВАЕМ УРОВНИ ПРОКАЧКИ ИЗ МАГАЗИНА С ЛИМИТОМ ДО 100 УРОВНЯ ---
		if index == 0:   # Оружие 1 (Пистолет)
			var cur_lvl = min(100, SaveManager.pistol_level) # 🔥 ЖЕСТКИЙ ЛИМИТ 100
			damage = 1.0 + (cur_lvl - 1) * 0.5
			bullet_speed = 500.0
			attack_speed = 0.4
			bullet_speed += (cur_lvl - 1) * 20.0
			
			# Назначаем пистолетное дуло активным
			current_muzzle = muzzle_pistol
			current_flash = flash_pistol
			
		elif index == 1: # Оружие 2 (Автомат)
			var cur_lvl = min(100, SaveManager.submachine_level) # 🔥 ЖЕСТКИЙ ЛИМИТ 100
			damage = 0.5 + (cur_lvl - 1) * 0.2
			bullet_speed = 700.0
			attack_speed = 0.15
			attack_speed = max(0.05, 0.15 - (cur_lvl - 1) * 0.01)
			
			# Назначаем автоматное дуло active
			current_muzzle = muzzle_smg
			current_flash = flash_smg
			
		elif index == 2: # Оружие 3 (Дробовик)
			var cur_lvl = min(100, SaveManager.shotgun_level) # 🔥 ЖЕСТКИЙ ЛИМИТ 100
			damage = 3.0 + (cur_lvl - 1) * 1.0
			bullet_speed = 400.0
			
			# 🔥 ФИКС СКОРОСТРЕЛЛЬНОСТИ: Ограничено максом, расчет идет максимум до 100 уровня пушки
			attack_speed = max(0.2, 0.8 - (cur_lvl - 1) * 0.02)
			
			# Назначаем дробовиковое дуло активным
			current_muzzle = muzzle_shotgun
			current_flash = flash_shotgun
			
		shoot_timer.wait_time = attack_speed

# Функция для выстрела
func fire() -> void:
	# Стреляем, только если таймер не занят перезарядкой и дуло успешно привязалось
	if shoot_timer.is_stopped() and bullet_scene != null and current_muzzle != null:
		
		# === 🔥 ВКЛЮЧЕНИЕ ВСПЫШКИ ОГНЯ ИМЕННО ДЛЯ ТЕКУЩЕЙ ПУШКИ ===
		if current_flash != null:
			current_flash.visible = true
			get_tree().create_timer(0.05).timeout.connect(func(): current_flash.visible = false)
		
		# 🔥 УЛЬТИМАТИВНАЯ ЛОГИКА ДЛЯ ДРОБОВИКА (индекс 2) — авто-расчет веера пуль с лимитом до 100 ур.
		if current_weapon_index == 2:
			var cur_lvl = min(100, SaveManager.shotgun_level) # 🔥 ЖЕСТКИЙ ЛИМИТ НА РАСЧЕТ ПУЛЬ
			
			# 1. Вычисляем количество пуль: на 100-м уровне будет ровно 3 + 10 = 13 пуль!
			var extra_bullets = cur_lvl / 10
			var total_bullets = 3 + extra_bullets
			
			# 2. Вычисляем общий угол разлета веера: чем больше пуль, тем шире сектор обстрела
			var total_spread = 0.4 + (extra_bullets * 0.05)
			
			# 3. Спавним пульки и идеально ровно распределяем их по углам (макс 13 пуль, FPS стабилен!)
			for i in range(total_bullets):
				var angle = 0.0
				if total_bullets > 1:
					# Рассчитываем шаг смещения для каждой дробины
					angle = -total_spread / 2.0 + (float(i) / (total_bullets - 1)) * total_spread
					
				var bullet = bullet_scene.instantiate()
				bullet.global_position = current_muzzle.global_position # Спавн из дула дробовика
				bullet.global_rotation = global_rotation + angle 
				if bullet.has_method("setup"):
					bullet.setup(damage, bullet_speed)
				get_tree().current_scene.add_child(bullet)
				
		# ЛОГИКА ДЛЯ ОСТАЛЬНЫХ ПУШЕК (Пистолет и Автомат)
		else:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = current_muzzle.global_position # Спавн из дула пистолета или автомата
			bullet.global_rotation = global_rotation
			if bullet.has_method("setup"):
				bullet.setup(damage, bullet_speed)
			get_tree().current_scene.add_child(bullet)
		
		# Запускаем перезарядку
		shoot_timer.start()
