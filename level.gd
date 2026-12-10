extends Node2D

var pause_button: Button = null
var pause_panel: Panel = null
var resume_button: Button = null
var menu_button: Button = null

func _ready() -> void:
	# Автоматический поиск узлов по всей сцене, чтобы пути больше никогда не ломались!
	pause_button = find_child("PauseButton", true, false) as Button
	pause_panel = find_child("PausePanel", true, false) as Panel
	resume_button = find_child("ResumeButton", true, false) as Button
	menu_button = find_child("MenuButton", true, false) as Button
	
	# Проверяем, что всё нашлось, чтобы игра не вылетала
	if pause_button and pause_panel and resume_button and menu_button:
		# Кодом намертво связываем клики по кнопкам паузы
		pause_button.pressed.connect(_on_pause_pressed)
		resume_button.pressed.connect(_on_resume_pressed)
		menu_button.pressed.connect(_on_menu_pressed)
		print("✅ СИСТЕМА ПАУЗЫ УСПЕШНО ЗАПУЩЕНА!")
	else:
		print("⚠ ОШИБКА: Проверь имена кнопок на сцене! Какая-то кнопка названа не так.")

# 1. СЛУШАЕМ КЛАВИАТУРУ (кнопка Escape)
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"): # Escape по умолчанию в Godot
		if pause_panel == null: return
		if not get_tree().paused:
			_on_pause_pressed()
		else:
			_on_resume_pressed()

# 2. НАЖАТИЕ НА КНОПКУ ПАУЗЫ СВЕРХУ
func _on_pause_pressed() -> void:
	if pause_panel:
		pause_panel.visible = true # Показываем меню
		get_tree().paused = true   # Намертво останавливаем весь мир игры!

# 3. КНОПКА "ПРОДОЛЖИТЬ"
func _on_resume_pressed() -> void:
	if pause_panel:
		pause_panel.visible = false # Прячем меню
		get_tree().paused = false   # Оживляем мир обратно!

# 4. КНОПКА "В МЕНЮ"
func _on_menu_pressed() -> void:
	get_tree().paused = false # Снимаем паузу перед выходом, чтобы главное меню не зависло!
	get_tree().change_scene_to_file("res://Menu.tscn") # Переход к Тони Монтане
