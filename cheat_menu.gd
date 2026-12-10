extends Node2D

# Ссылки на кнопки. Проверь, чтобы в регионе сцены слева они назывались точно так же!
@onready var million_btn: Button = $MillionButton   # Кнопка "ПЛЮС МИЛЛИОН К ВАЛЮТАМ"
@onready var reset_btn: Button = $ResetButton       # Кнопка "ПОЛНЫЙ СБРОС ИГРЫ"
@onready var lvl10_btn: Button = $LevelTenButton    # Кнопка "Старт с 10 уровня сложности"

func _ready() -> void:
	# Подключаем сигналы кнопок кодом, чтобы не возиться в интерфейсе
	million_btn.pressed.connect(_on_million_pressed)
	reset_btn.pressed.connect(_on_reset_pressed)
	lvl10_btn.pressed.connect(_on_lvl10_pressed)
	
	# При открытии меню сразу красим текст кнопки в нужный цвет!
	_update_lvl10_button_text()

# ЛОГИКА КНОПКИ: ПЛЮС МИЛЛИОН К ВАЛЮТАМ
func _on_million_pressed() -> void:
	# Закидываем по миллиону в каждую ячейку глобального кошелька
	SaveManager.crystals_green += 1000000
	SaveManager.crystals_purple += 1000000
	SaveManager.crystals_red += 1000000
	
	# Сразу принудительно сохраняем новые миллионы в память телефона/ПК
	SaveManager.save_game()
	print("💰 ЧИТ АКТИВИРОВАН: +1 000 000 ко всем кристаллам!")

# ЛОГИКА КНОПКИ: ПОЛНЫЙ СБРОС ИГРЫ
func _on_reset_pressed() -> void:
	# 1. Намертво обнуляем кошелек пользователя
	SaveManager.crystals_green = 0
	SaveManager.crystals_purple = 0
	SaveManager.crystals_red = 0
	
	# 2. Сбрасываем оружие до стартовых настроек
	SaveManager.pistol_level = 1
	SaveManager.submachine_unlocked = false
	SaveManager.submachine_level = 0
	SaveManager.shotgun_unlocked = false
	SaveManager.shotgun_level = 0
	
	# 3. Берем в руки базовый пистолет
	SaveManager.equipped_weapon = 0
	
	# 4. ПОЛНЫЙ СБРОС ВСЕХ НАВЫКОВ ДО НУЛЯ (ВКЛЮЧАЯ МАГНИТ)
	SaveManager.piercing_level = 0
	SaveManager.crit_level = 0
	SaveManager.evasion_level = 0
	SaveManager.speed_level = 0
	SaveManager.vampire_level = 0
	SaveManager.gold_mine_level = 0
	SaveManager.magnet_level = 0 # === 🧲 ДОБАВЛЕНО: Сбрасываем уровень магнитного вакуума ===
	
	# 5. СБРОС ИСТОРИЧЕСКОГО РЕКОРДА ВРЕМЕНИ В АБСОЛЮТНЫЙ НОЛЬ
	SaveManager.best_time = 0
	
	# === 🛑 ОТКЛЮЧАЕМ ЧИТ УРОВНЯ ПРИ ПОЛНОМ СБРОСЕ ===
	SaveManager.cheat_start_level_10 = false
	
	# 6. Записываем эти чистые нули поверх старого файла сохранения на диске
	SaveManager.save_game()
	
	# Обновляем кнопку, чтобы она снова загорелась красным
	_update_lvl10_button_text()
	print("🪓 ПРОГРЕСС ОБНУЛЕН: Оружие, кошелёк, все навыки (включая Магнит), читы и рекорд времени сброшены!")

# === 🔥 ЛОГИКА НАЖАТИЯ НА КНОПКУ ЧИТ-УРОВНЯ ===
func _on_lvl10_pressed() -> void:
	# Переключаем true на false или наоборот при каждом клике
	SaveManager.cheat_start_level_10 = !SaveManager.cheat_start_level_10
	SaveManager.save_game()
	
	# Перерисовываем сочные цвета и надпись
	_update_lvl10_button_text()

# Функция, которая меняет цвет всей кнопки в зависимости от её состояния
func _update_lvl10_button_text() -> void:
	if lvl10_btn != null:
		if SaveManager.cheat_start_level_10:
			lvl10_btn.text = "Старт с 10 уровня сложности (вкл)"
			lvl10_btn.modulate = Color(0.3, 1.0, 0.3) # Яркий зелёный цвет кнопки
		else:
			lvl10_btn.text = "Старт с 10 уровня сложности (выкл)"
			lvl10_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) # В твой цвет возвращаем

# НАЖАТИЯ НА КНОПКУ НАЗАД В МЕНЮ
func _on_button_3_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu.tscn")
