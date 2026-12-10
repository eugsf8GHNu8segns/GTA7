extends Node

# Сигнал оставим для экрана смерти Х3
signal reward_video_closed(success: bool)

# Переменные для жесткого перехвата шрифта на турецком
var is_turkish: bool = false
var turkish_font: Font = null

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS # Реклама работает всегда
	
	# === 🌍 АВТО-ПЕРЕХВАТ ЯЗЫКА ДЛЯ ЯНДЕКС ИГР ===
	if JavaScriptBridge.has_method("eval"):
		var yandex_lang = JavaScriptBridge.eval("if(typeof yandexSdk !== 'undefined' && yandexSdk.environment) { yandexSdk.environment.i18n.lang; } else { 'ru'; }")
		if yandex_lang != null:
			var current_lang = str(yandex_lang)
			TranslationServer.set_locale(current_lang)
			print("🌍 SDK ЯНДЕКСА: Успешно включен язык интерфейса: ", current_lang)
			
			if current_lang == "tr":
				is_turkish = true
				# Грузим твой новый проверенный турецкий шрифт
				turkish_font = load("res://Fonts/TurkishFont.otf")
				if turkish_font != null:
					print("🇹🇷 ТУРЦИЯ: Бронебойный режим шрифта активирован!")

# 🔥 АБСОЛЮТНОЕ ОРУЖИЕ: Насильно выжигает старый шрифт и шьёт новый во все углы сцены!
func apply_turkish_font(node: Node) -> void:
	if not is_turkish or turkish_font == null or node == null: return
	
	# Проверяем тексты и кнопки
	if node is Label or node is Button:
		# 1. Сначала полностью стираем старую тему overrides, если она там залипла
		node.remove_theme_font_override("font")
		# 2. Насильно шьем новый турецкий шрифт в самый глубокий слой
		node.add_theme_font_override("font", turkish_font)
		
		# 3. Фикс размера: делаем шрифт чуть компактнее (например, 16 пикселей), 
		# чтобы длинные турецкие слова гарантированно влезли в кнопки и не выпирали!
		node.add_theme_font_size_override("font_size", 16)
		
	# Рекурсивно пробиваем абсолютно все дочерние узлы сцены
	for child in node.get_children():
		apply_turkish_font(child)

# === 🎬 ВЫЗОВ РЕКЛАМЫ ЗА ВОЗНАГРАЖДЕНИЕ ===
func show_reward_video(id_action: String) -> void:
	print("🎬 SDK: Запрос на запуск Reward Video для: ", id_action)
	if not JavaScriptBridge.has_method("eval"):
		print("🖥️ ТЕСТ: Браузер Яндекса не найден. Выдаем награду автоматически...")
		_on_reward_received(id_action)
		return
	JavaScriptBridge.eval("window.showYandexReward('" + id_action + "');")

# === 🎯 ФУНКЦИИ ОТВЕТА ОТ ЯНДЕКСА ===
func _on_reward_received(id_action: String) -> void:
	print("💰 SDK: Реклама досмотрена до конца! Награда за: ", id_action)
	reward_video_closed.emit(true)
	
	var shop = get_tree().current_scene.find_child("ShopMenu", true, false)
	if shop == null: shop = get_tree().current_scene.find_child("shop_menu", true, false)
	if shop != null and shop.has_method("unlock_weapon_via_ad"):
		shop.unlock_weapon_via_ad(id_action)
		
	if id_action.begins_with("skill_"):
		var skill_id = int(id_action.replace("skill_", ""))
		var skills_menu = get_tree().current_scene.find_child("SkillsMenu", true, false)
		if skills_menu == null: skills_menu = get_tree().current_scene.find_child("skills_menu", true, false)
		if skills_menu != null and skills_menu.has_method("_execute_skill_upgrade"):
			skills_menu._execute_skill_upgrade(skill_id)

func _on_reward_failed() -> void:
	print("❌ SDK: Реклама закрыта раньше времени.")
	reward_video_closed.emit(false)
