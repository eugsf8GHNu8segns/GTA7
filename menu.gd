extends Node2D

# Список доступных языков по кругу
var languages: Array[String] = ["ru", "en", "tr"]

func _ready() -> void:
	# Подключаем клик по кнопке смены языка
	var lang_btn = get_node_or_null("LangButton")
	if lang_btn != null:
		lang_btn.pressed.connect(_on_lang_button_pressed)
		
	# Обновляем все тексты при входе в меню
	update_ui_texts()

func _on_lang_button_pressed() -> void:
	# Узнаём текущий язык (берём первые 2 буквы, например "ru" из "ru_RU")
	var current = TranslationServer.get_locale().substr(0, 2)
	var index = languages.find(current)
	
	# Берём следующий язык по кругу (если был tr, вернётся на ru)
	var next_index = (index + 1) % languages.size()
	var next_lang = languages[next_index]
	
	# Моментально переключаем язык во всей игре!
	TranslationServer.set_locale(next_lang)
	update_ui_texts()

func update_ui_texts() -> void:
	# Обновляем текст на кнопке языка (RU / EN / TR)
	var lang_btn = get_node_or_null("LangButton")
	if lang_btn != null:
		# Если кнопка обычная Button — меняем её текст напрямую
		if "text" in lang_btn:
			lang_btn.text = TranslationServer.get_locale().substr(0, 2).to_upper()
		# Если кнопка TextureButton с дочерним Label — меняем текст внутри Label
		elif lang_btn.has_node("Label"):
			lang_btn.get_node("Label").text = TranslationServer.get_locale().substr(0, 2).to_upper()
		
	# Мультиязычный перевод кнопок и названия меню
	if has_node("TitleLabel"): $TitleLabel.text = tr("KEY_GAME_TITLE")
	if has_node("WeaponsButton"): $WeaponsButton.text = tr("KEY_MENU_WEAPONS")
	if has_node("SkillsButton"): $SkillsButton.text = tr("KEY_MENU_SKILLS")
	if has_node("ExitButton"): $ExitButton.text = tr("KEY_MENU_EXIT")
	if has_node("StartButton"): $StartButton.text = tr("KEY_START")

# === ТВОИ СТАНДАРТНЫЕ КНОПКИ ПЕРЕХОДОВ ===
func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://loading_screen.tscn")

func _on_store_pressed() -> void:
	get_tree().change_scene_to_file("res://shop_menu.scn")

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://cheat_menu.tscn")

func _on_play_3_pressed() -> void:
	get_tree().change_scene_to_file("res://skills_menu.scn")

func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file("res://cheats_menu.tscn")
