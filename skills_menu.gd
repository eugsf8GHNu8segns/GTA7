extends Control

# Ссылка на верхний текст баланса красных камней (ПОДОГНАНО ПОД ТВОЙ RedBox)
@onready var red_label: Label = $HBoxContainer/RedBox/RedLabel
@onready var red_wallet_img: TextureRect = $HBoxContainer/RedBox/RedCrystalImg

# Ссылки на элементы управления 7 навыков (ОБНОВЛЕНО под новую структуру кнопок)
@onready var piercing_lvl: Label = $PiercingPanel/LevelLabel
@onready var piercing_btn: Button = $PiercingPanel/UpgradeButton
@onready var piercing_btn_label: Label = $PiercingPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var piercing_btn_img: TextureRect = $PiercingPanel/UpgradeButton/HBoxContainer/BtnCrystalImg

@onready var crit_lvl: Label = $CritPanel/LevelLabel
@onready var crit_btn: Button = $CritPanel/UpgradeButton
@onready var crit_btn_label: Label = $CritPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var crit_btn_img: TextureRect = $CritPanel/UpgradeButton/HBoxContainer/BtnCrystalImg

@onready var evasion_lvl: Label = $EvasionPanel/LevelLabel
@onready var evasion_btn: Button = $EvasionPanel/UpgradeButton
@onready var evasion_btn_label: Label = $EvasionPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var evasion_btn_img: TextureRect = $EvasionPanel/UpgradeButton/HBoxContainer/BtnCrystalImg

@onready var speed_lvl: Label = $SpeedPanel/LevelLabel
@onready var speed_btn: Button = $SpeedPanel/UpgradeButton
@onready var speed_btn_label: Label = $SpeedPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var speed_btn_img: TextureRect = $SpeedPanel/UpgradeButton/HBoxContainer/BtnCrystalImg

@onready var vampire_lvl: Label = $VampirePanel/LevelLabel
@onready var vampire_btn: Button = $VampirePanel/UpgradeButton
@onready var vampire_btn_label: Label = $VampirePanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var vampire_btn_img: TextureRect = $VampirePanel/UpgradeButton/HBoxContainer/BtnCrystalImg

@onready var gold_mine_lvl: Label = $GoldMinePanel/LevelLabel
@onready var gold_mine_btn: Button = $GoldMinePanel/UpgradeButton
@onready var gold_mine_btn_label: Label = $GoldMinePanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var gold_mine_btn_img: TextureRect = $GoldMinePanel/UpgradeButton/HBoxContainer/BtnCrystalImg

@onready var magnet_lvl: Label = $MagnetPanel/LevelLabel
@onready var magnet_btn: Button = $MagnetPanel/UpgradeButton
@onready var magnet_btn_label: Label = $MagnetPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var magnet_btn_img: TextureRect = $MagnetPanel/UpgradeButton/HBoxContainer/BtnCrystalImg

# 🔥 ССЫЛКИ НА ТВОИ НОВЫЕ КНОПКИ РЕКЛАМЫ ПО БОКАМ (ПОД КЛИН БУКВА В БУКВУ)
@onready var piercing_ad_btn: Button = $PiercingPanel/PiercingAdBtn
@onready var crit_ad_btn: Button = $CritPanel/CritAdBtn
@onready var evasion_ad_btn: Button = $EvasionPanel/EvasionAdBtn
@onready var speed_ad_btn: Button = $SpeedPanel/SpeedAdBtn
@onready var vampire_ad_btn: Button = $VampirePanel/VampireAdBtn
@onready var gold_mine_ad_btn: Button = $GoldMinePanel/GoldMineAdBtn
@onready var magnet_ad_btn: Button = $MagnetPanel/MagnetAdBtn

func _ready() -> void:
	# === 🎯 ЖЕЛЕЗОБЕТОННОЕ ВЕРТИКАЛЬНОЕ ВЫРАВНИВАНИЕ И УВЕЛИЧЕНИЕ КОШЕЛЬКА ЧЕРЕЗ КОД ===
	if red_wallet_img != null:
		red_wallet_img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		red_wallet_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		red_wallet_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		red_wallet_img.custom_minimum_size = Vector2(32, 32)
		
	# === ВЕРТИКАЛЬНОЕ ВЫРАВНИВАНИЕ ВСЕХ СТАРЫХ КНОПОК ===
	var btn_labels = [piercing_btn_label, crit_btn_label, evasion_btn_label, speed_btn_label, vampire_btn_label, gold_mine_btn_label, magnet_btn_label]
	var btn_imgs = [piercing_btn_img, crit_btn_img, evasion_btn_img, speed_btn_img, vampire_btn_img, gold_mine_btn_img, magnet_btn_img]
	
	for lbl in btn_labels:
		if lbl != null: lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for img in btn_imgs:
		if img != null: img.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	# Кодом намертво связываем клики по кнопкам за кристаллы
	piercing_btn.pressed.connect(func(): _on_skill_clicked(0))
	crit_btn.pressed.connect(func(): _on_skill_clicked(1))
	evasion_btn.pressed.connect(func(): _on_skill_clicked(2))
	speed_btn.pressed.connect(func(): _on_skill_clicked(3))
	vampire_btn.pressed.connect(func(): _on_skill_clicked(4))
	gold_mine_btn.pressed.connect(func(): _on_skill_clicked(5))
	magnet_btn.pressed.connect(func(): _on_skill_clicked(6))
	
	# 🔥 КОДОМ НАМЕРТВО СВЯЗЫВАЕМ КЛИКИ ПО ТВОИМ НОВЫМ КНОПКАМ РЕКЛАМЫ
	if piercing_ad_btn: piercing_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(0))
	if crit_ad_btn: crit_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(1))
	if evasion_ad_btn: evasion_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(2))
	if speed_ad_btn: speed_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(3))
	if vampire_ad_btn: vampire_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(4))
	if gold_mine_ad_btn: gold_mine_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(5))
	if magnet_ad_btn: magnet_ad_btn.pressed.connect(func(): _on_skill_ad_clicked(6))
	
	# Подключаем кнопку выхода обратно к Тони Монтане
	if has_node("CloseButton"):
		$CloseButton.pressed.connect(func(): get_tree().change_scene_to_file("res://Menu.tscn"))
		
	update_skills_ui()

# ГЛАВНАЯ ФУНКЦИЯ ОБНОВЛЕНИЯ ИНТЕРФЕЙСА СКИЛЛОВ
func update_skills_ui() -> void:
	if red_label != null: red_label.text = ": " + str(SaveManager.crystals_red)
	
	# === 🎯 ФИКС: У Магнита исправлено имя ad_btn на magnet_ad_btn, буквы совпали идеально! ===
	_setup_skill_slot(SaveManager.piercing_level, piercing_lvl, piercing_btn, piercing_btn_label, piercing_btn_img, piercing_ad_btn, 15)
	_setup_skill_slot(SaveManager.crit_level, crit_lvl, crit_btn, crit_btn_label, crit_btn_img, crit_ad_btn, 20)
	_setup_skill_slot(SaveManager.evasion_level, evasion_lvl, evasion_btn, evasion_btn_label, evasion_btn_img, evasion_ad_btn, 15)
	_setup_skill_slot(SaveManager.speed_level, speed_lvl, speed_btn, speed_btn_label, speed_btn_img, speed_ad_btn, 10)
	_setup_skill_slot(SaveManager.vampire_level, vampire_lvl, vampire_btn, vampire_btn_label, vampire_btn_img, vampire_ad_btn, 20)
	_setup_skill_slot(SaveManager.gold_mine_level, gold_mine_lvl, gold_mine_btn, gold_mine_btn_label, gold_mine_btn_img, gold_mine_ad_btn, 30)
	_setup_skill_slot(SaveManager.magnet_level, magnet_lvl, magnet_btn, magnet_btn_label, magnet_btn_img, magnet_ad_btn, 40)

# ВСПМОГАТЕЛЬНАЯ ФУНКЦИЯ ДЛЯ КРАСИВОЙ ОТРИСОВКИ ЦЕН И АВТО-СКРЫТИЯ РЕКЛАМЫ НА МАКСИМУМЕ
# ВСПМОГАТЕЛЬНАЯ ФУНКЦИЯ ДЛЯ КРАСИВОЙ ОТРИСОВКИ ЦЕН, ЛОКАЛИЗАЦИИ И АВТО-СКРЫТИЯ РЕКЛАМЫ
# ВСПМОГАТЕЛЬНАЯ ФУНКЦИЯ ДЛЯ КРАСИВОЙ ОТРИСОВКИ ЦЕН, ЛОКАЛИЗАЦИИ, АВТО-СКРЫТИЯ И ФИКСА РАЗМЕРА ШРИФТА
# ВСПМОГАТЕЛЬНАЯ ФУНКЦИЯ ДЛЯ КРАСИВОЙ ОТРИСОВКИ ЦЕН, ЛОКАЛИЗАЦИИ, АВТО-СКРЫТИЯ И ФИКСА РАЗМЕРА ШРИФТА
func _setup_skill_slot(current_lvl: int, lvl_label: Label, upgrade_btn: Button, btn_label: Label, btn_img: TextureRect, ad_btn: Button, base_cost: int) -> void:
	if current_lvl >= 5:
		# Когда навык вкачан на максимум, пишем "МАКС 5/5"
		if lvl_label != null:
			lvl_label.text = tr("KEY_MAX") + " 5/5"
			lvl_label.add_theme_font_size_override("font_size", 14) # Уменьшаем шрифт, чтобы не выпирал
			
		if btn_label != null: btn_label.text = tr("KEY_MAX")
		if btn_img != null: btn_img.visible = false 
		upgrade_btn.disabled = true
		
		# Прячем рекламу через наш неубиваемый фикс
		if ad_btn != null: ad_btn.visible = false
		else:
			var panel = upgrade_btn.get_parent()
			if panel != null:
				for child in panel.get_children():
					if child is Button and ("AdBtn" in child.name or "ad_btn" in child.name): child.visible = false
	else:
		# 🔥 ЧИСТЫЙ СЧЁТЧИК: Убрали слово "Вкачать"! Теперь пишется просто "0/5", "1/5" и т.д.
		if lvl_label != null:
			lvl_label.text = str(current_lvl) + "/5"
			lvl_label.add_theme_font_size_override("font_size", 18) # Возвращаем обычный сочный размер шрифта
			
		var cost = (current_lvl + 1) * base_cost
		if btn_label != null: btn_label.text = tr("KEY_UPGRADE") + str(cost) + " "
		if btn_img != null: btn_img.visible = true
		upgrade_btn.disabled = false
		
		# Показываем рекламную кнопку обратно и сразу переводим её текст кодом
		if ad_btn != null: 
			ad_btn.visible = true
			ad_btn.text = tr("KEY_AD_BUTTON")
		else:
			var panel = upgrade_btn.get_parent()
			if panel != null:
				for child in panel.get_children():
					if child is Button and ("AdBtn" in child.name or "ad_btn" in child.name):
						child.visible = true
						child.text = tr("KEY_AD_BUTTON")

# 1. ЛОГИКА НАЖАТИЯ (ПРОКАЧКА ЗА КРАСНЫЕ КРИСТАЛЛЫ)
func _on_skill_clicked(skill_id: int) -> void:
	var current_lvl: int = 0
	var base_cost: int = 0
	
	match skill_id:
		0: current_lvl = SaveManager.piercing_level; base_cost = 15
		1: current_lvl = SaveManager.crit_level; base_cost = 20
		2: current_lvl = SaveManager.evasion_level; base_cost = 15
		3: current_lvl = SaveManager.speed_level; base_cost = 10
		4: current_lvl = SaveManager.vampire_level; base_cost = 20
		5: current_lvl = SaveManager.gold_mine_level; base_cost = 30
		6: current_lvl = SaveManager.magnet_level; base_cost = 40
		
	if current_lvl < 5:
		var cost = (current_lvl + 1) * base_cost
		if SaveManager.crystals_red >= cost:
			SaveManager.crystals_red -= cost
			_execute_skill_upgrade(skill_id)

# 2. 🔥 НОВАЯ ЛОГИКА: КЛИК ПО ПРОСТЫМ КНОПКАМ РЕКЛАМЫ (ПРЯМОЙ БЕЗОПАСНЫЙ ВЫЗОВ)
func _on_skill_ad_clicked(skill_id: int) -> void:
	# На ПК или в APK на Самсунге — качаем сразу на месте, забивая на интернет
	if not JavaScriptBridge.has_method("eval"):
		print("🖥️ ТЕСТ НАВЫКОВ: Бесплатная прокачка сработала напрямую!")
		_execute_skill_upgrade(skill_id)
		return
		
	# На Яндекс Играх в браузере — шлём запрос в SDK с большими буквами YandexSDK!
	var sdk = get_node_or_null("/root/YandexSDK")
	if sdk != null:
		var action_name = "skill_" + str(skill_id)
		sdk.show_reward_video(action_name)

# 3. ФУНКЦИЯ ЧЕСТНОГО ЗАЧИСЛЕНИЯ УРОВНЯ В ПАМЯТЬ ТЕЛЕФОНА (Вызывается и от теста, и от Яндекса!)
func _execute_skill_upgrade(id: int) -> void:
	if id == 0 and SaveManager.piercing_level < 5: SaveManager.piercing_level += 1
	elif id == 1 and SaveManager.crit_level < 5: SaveManager.crit_level += 1
	elif id == 2 and SaveManager.evasion_level < 5: SaveManager.evasion_level += 1
	elif id == 3 and SaveManager.speed_level < 5: SaveManager.speed_level += 1
	elif id == 4 and SaveManager.vampire_level < 5: SaveManager.vampire_level += 1
	elif id == 5 and SaveManager.gold_mine_level < 5: SaveManager.gold_mine_level += 1
	elif id == 6 and SaveManager.magnet_level < 5: SaveManager.magnet_level += 1
	
	SaveManager.save_game()
	update_skills_ui()
