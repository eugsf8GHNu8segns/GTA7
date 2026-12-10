extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# --- ССЫЛКА НА ПОЛОСКУ ЗДОРОВЬЯ ВРАГА ---
# Проверь, чтобы твой ProgressBar в сцене врага назывался ровно: EnemyHealthBar
@onready var enemy_health_bar: ProgressBar = $EnemyHealthBar

# --- ДОБАВЛЕНО: ССЫЛКА НА СЦЕНУ КРИСТАЛЛА ---
# Сюда в Инспекторе справа мы перетащим файл Crystal.tscn
@export var crystal_scene: PackedScene 

@export var speed: float = 140.0
@export var health: float = 3.0

# --- НАСТРОЙКИ АТАКИ ВРАГА ---
var attack_damage: float = 10.0   # Сколько ХП отнимает один укус
var attack_cooldown: float = 1.0 # Раз в сколько секунд враг кусает
var attack_timer: float = 0.0     # Таймер перезарядки укуса

var player: Node2D = null
var current_type: int = 0
var monster_name: String = "zombie_green" 
var is_dead: bool = false

# === 🎯 НОВОЕ: Переменная, куда код запишет цвет крови конкретного зомби ===
var blood_color: Color = Color(0.65, 0.0, 0.0, 1.0) 

func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().current_scene.find_child("Player")
	set_enemy_type(0)

func set_enemy_type(type_id: int) -> void:
	current_type = type_id
	is_dead = false
	
	# Настройки здоровья, скорости и ЦВЕТА КРОВИ под каждый тип
	if current_type == 0:
		monster_name = "zombie_green"
		health = 3.0
		speed = 110.0
		scale = Vector2(1.0, 1.0)
		attack_damage = 10.0
		blood_color = Color(0.0, 0.55, 0.0, 1.0) # 🟢 Сочная зелёная жижа!
		
	elif current_type == 1:
		monster_name = "zombie_purple"
		health = 4.0
		speed = 95.0
		scale = Vector2(1.0, 1.0)
		attack_damage = 15.0
		blood_color = Color(0.45, 0.0, 0.65, 1.0) # 🟣 Фиолетовая инопланетная кровь!
		
	elif current_type == 2:
		monster_name = "zombie_red"
		health = 6.0
		speed = 80.0
		scale = Vector2(1.2, 1.2)
		attack_damage = 25.0
		blood_color = Color(0.65, 0.0, 0.0, 1.0) # 🔴 Классическая густая красная кровь!
		
	elif current_type == 3:
		monster_name = "bat"
		health = 1.0
		speed = 210.0
		scale = Vector2(0.8, 0.8)
		attack_damage = 5.0
		blood_color = Color(0.3, 0.0, 0.0, 1.0) # 🦇 Тёмно-бордовая кровь для летучей мыши

	# === 🎯 ИСПРАВЛЕНО: ДИНАМИЧЕСКИЙ РАСЧЁТ СЛОЖНОСТИ (+5% ЗА КАЖДЫЙ ЭТАП) ===
	var current_difficulty: int = 0
	var spawner = get_tree().current_scene.find_child("enemy_spawner", true, false)
	if spawner == null:
		spawner = get_tree().current_scene.find_child("EnemySpawner", true, false)
		
	if spawner != null:
		if "current_wave" in spawner: current_difficulty = spawner.current_wave
		elif "difficulty_level" in spawner: current_difficulty = spawner.difficulty_level
		elif "real_time_alive" in spawner: current_difficulty = int(spawner.real_time_alive / 60)
		elif "time_elapsed" in spawner: current_difficulty = int(spawner.time_elapsed / 60)

	# Накручиваем ровно +5% здоровья за каждый шаг сложности
	var hp_multiplier = 1.0 + (float(current_difficulty) * 0.05)
	health = health * hp_multiplier

	# --- НАСТРОЙКА МАКСИМУМА ПОЛОСКИ ПОД ТИП ВРАГА ---
	if enemy_health_bar != null:
		enemy_health_bar.max_value = health
		enemy_health_bar.value = health
		enemy_health_bar.visible = true

	if monster_name == "bat":
		animated_sprite.play("bat_fly")
	else:
		animated_sprite.play("walk_" + monster_name)

func _physics_process(delta: float) -> void:
	if is_dead: return 
	
	if attack_timer > 0:
		attack_timer -= delta

	if player != null and player.get("is_dead") == true:
		velocity = Vector2.ZERO
		if monster_name != "bat":
			animated_sprite.play("idle_" + monster_name)
		else:
			animated_sprite.play("bat_fly")
		move_and_slide()
		return

	if player != null:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		
		if direction.x < 0:
			animated_sprite.flip_h = true
		else:
			animated_sprite.flip_h = false
			
		if monster_name == "bat":
			animated_sprite.play("bat_fly")
		else:
			if velocity.length() > 0:
				animated_sprite.play("walk_" + monster_name)
			else:
				animated_sprite.play("idle_" + monster_name)
			
		move_and_slide()
		
		var overlapping_bodies = $HitBox.get_overlapping_bodies()
		for body in overlapping_bodies:
			if body.name == "Player" and body.get("is_dead") == false and attack_timer <= 0:
				if body.has_method("take_damage"):
					body.take_damage(attack_damage)
					attack_timer = attack_cooldown 

func take_damage(amount: float) -> void:
	if is_dead or health <= 0: return
	
	health -= amount
	
	# === 🎯 РОЖДЕНИЕ РАЗНОЦВЕТНЫХ БРЫЗГ ПРИ ПОПАДАНИИ ПУЛИ ===
	_spawn_blood_splatter(8, 160.0)
	
	# === 🔊 УЛЬТРА-ТИХИЙ ДИНАМИЧЕСКИЙ ЗВУК ПОПАДАНИЯ ПУЛИ ===
	var hit_sound = AudioStreamPlayer2D.new()
	hit_sound.stream = load("res://Audio/zombie_hit.mp3")
	hit_sound.volume_db = -22.0 
	get_tree().current_scene.add_child(hit_sound)
	hit_sound.global_position = global_position
	hit_sound.play()
	hit_sound.finished.connect(hit_sound.queue_free)
	
	if enemy_health_bar != null:
		enemy_health_bar.value = health
	
	animated_sprite.modulate = Color(5, 5, 5, 1)
	await get_tree().create_timer(0.1).timeout
	animated_sprite.modulate = Color(1, 1, 1, 1)
	
	if health <= 0 and not is_dead:
		die()

func die() -> void:
	if is_dead: return
	is_dead = true
	
	velocity = Vector2.ZERO 
	$CollisionShape2D.disabled = true 
	
	# === 🎯 МЕГА-ВЗРЫВ РАЗНОЦВЕТНОЙ КР КРОВИ ПРИ ПОЛНОЙ СМЕРТИ ===
	_spawn_blood_splatter(25, 240.0)
	
	if has_node("HitBox/CollisionShape2D"):
		$HitBox/CollisionShape2D.set_deferred("disabled", true)
	
	# === 🔊 УЛЬТРА-ТИХИЙ ДИНАМИЧЕСКИЙ ЗВУК СМЕРТИ ЗОМБИ ===
	var die_sound = AudioStreamPlayer2D.new()
	die_sound.stream = load("res://Audio/zombie_die.mp3")
	die_sound.volume_db = -20.0 
	get_tree().current_scene.add_child(die_sound)
	die_sound.global_position = global_position
	die_sound.play()
	die_sound.finished.connect(die_sound.queue_free)
	
	if enemy_health_bar != null:
		enemy_health_bar.visible = false
		
	if SaveManager.vampire_level > 0:
		var live_player = get_tree().current_scene.find_child("Player")
		if live_player != null and live_player.get("is_dead") == false:
			var heal_amount = float(SaveManager.vampire_level)
			var max_hp = live_player.get("max_health") if "max_health" in live_player else 100.0
			
			live_player.current_health = min(max_hp, live_player.current_health + heal_amount)
			
			if "health_bar" in live_player and live_player.health_bar != null:
				live_player.health_bar.value = live_player.current_health
	
	if crystal_scene != null:
		var crystal = crystal_scene.instantiate()
		crystal.global_position = global_position
		
		var spawn_type: int = 0
		if current_type == 1 or current_type == 3:
			spawn_type = 1
		elif current_type == 2:
			spawn_type = 2
			
		if crystal.has_method("init_crystal"):
			crystal.init_crystal(spawn_type)
			
		get_tree().current_scene.add_child(crystal)
	
	if monster_name == "bat":
		queue_free()
	else:
		animated_sprite.play("death_" + monster_name)
		await animated_sprite.animation_finished
		queue_free()

# --- 🎯 УЛЬТИМАТИВНАЯ ФУНКЦИЯ ГЕНЕРАЦИИ ЦВЕТНЫХ КАРТИН ЧЕРЕЗ КОД ---
func _spawn_blood_splatter(amount: int, particle_speed: float) -> void:
	var blood = CPUParticles2D.new()
	get_tree().current_scene.add_child(blood)
	blood.global_position = global_position
	
	blood.amount = amount
	blood.explosiveness = 1.0
	blood.one_shot = true
	blood.draw_order = CPUParticles2D.DRAW_ORDER_INDEX
	
	# Вшиваем индивидуальный цвет крови под каждый тип зомби!
	blood.color = blood_color 
	
	blood.spread = 180.0
	blood.direction = Vector2.ZERO
	blood.gravity = Vector2(0, 300) # Сила притяжения тянет брызги вниз к асфальту
	
	blood.initial_velocity_min = particle_speed * 0.5
	blood.initial_velocity_max = particle_speed
	blood.scale_amount_min = 2.0
	blood.scale_amount_max = 5.0
	
	blood.emitting = true
	
	var timer = get_tree().create_timer(1.0)
	timer.timeout.connect(blood.queue_free)
