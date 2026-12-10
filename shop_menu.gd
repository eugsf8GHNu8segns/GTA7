extends Control

# Ссылки на верхние тексты кристаллов (ПОДОГНАНО ПОД ТВОЙ PurlpeBox)
@onready var green_label: Label = $HBoxContainer/GreenBox/GreenLabel
@onready var purple_label: Label = $HBoxContainer/PurlpeBox/PurpleLabel
@onready var red_label: Label = $HBoxContainer/RedBox/RedLabel

# Ссылки на КАРТИНКИ кристаллов в кошельке для вертикального фикса и увеличения
@onready var green_wallet_img: TextureRect = $HBoxContainer/GreenBox/GreenCrystalImg
@onready var purple_wallet_img: TextureRect = $HBoxContainer/PurlpeBox/PurlpeCrystalImg
@onready var red_wallet_img: TextureRect = $HBoxContainer/RedBox/RedCrystalImg

# Ссылки на элементы ПИСТОЛЕТА
@onready var pistol_lvl_label: Label = $PistolPanel/LevelLabel
@onready var pistol_btn: Button = $PistolPanel/UpgradeButton
@onready var pistol_btn_label: Label = $PistolPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var pistol_btn_img: TextureRect = $PistolPanel/UpgradeButton/HBoxContainer/BtnCrystalImg
@onready var pistol_img: TextureButton = $PistolPanel/PistolImg

# Ссылки на элементы АВТОМАТА
@onready var smg_lvl_label: Label = $SubmachinePanel/LevelLabel
@onready var smg_btn: Button = $SubmachinePanel/UpgradeButton
@onready var smg_btn_label: Label = $SubmachinePanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var smg_btn_img: TextureRect = $SubmachinePanel/UpgradeButton/HBoxContainer/BtnCrystalImg
@onready var smg_img: TextureButton = $SubmachinePanel/SmgImg
@onready var smg_ad_btn: Button = $SubmachinePanel/SmgAdButton # 🔥 КНОПКА РЕКЛАМЫ SMG

# Ссылки на элементы ДРОБОВИКА
@onready var shotgun_lvl_label: Label = $ShotgunPanel/LevelLabel
@onready var shotgun_btn: Button = $ShotgunPanel/UpgradeButton
@onready var shotgun_btn_label: Label = $ShotgunPanel/UpgradeButton/HBoxContainer/BtnLabel
@onready var shotgun_btn_img: TextureRect = $ShotgunPanel/UpgradeButton/HBoxContainer/BtnCrystalImg
@onready var shotgun_img: TextureButton = $ShotgunPanel/ShotgunImg
@onready var shotgun_ad_btn: Button = $ShotgunPanel/ShotgunAdButton # 🔥 КНОПКА РЕКЛАМЫ ДРОБОВИКА

# Сюда код сам сохранит текстуры из интерфейса, файлы на диске больше НЕ НУЖНЫ!
var img_green: Texture2D = null
var img_purple: Texture2D = null

func _ready() -> void:
	# === 🎯 ЖЕЛЕЗОБЕТОННОЕ ВЕРТИКАЛЬНОЕ ВЫРАВНИВАНИЕ И УВЕЛИЧЕНИЕ КРИСТАЛЛОВ ===
	var wallet_imgs = [green_wallet_img, purple_wallet_img, red_wallet_img]
	for w_img in wallet_imgs:
		if w_img != null:
			w_img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			w_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			w_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			w_img.custom_minimum_size = Vector2(32, 32)

	# === ВЕРТИКАЛЬНОЕ ВЫРАВНИВАНИЕ ВСЕХ КНОПОК ЧЕРЕЗ КОД ===
	var labels = [pistol_btn_label, smg_btn_label, shotgun_btn_label]
	var imgs = [pistol_btn_img, smg_btn_img, shotgun_btn_img]
	
	# Автоматически ровняем лейблы новых рекламных кнопок по вертикали
	if smg_ad_btn and smg_ad_btn.has_node("HBoxContainer/BtnLabel"):
		labels.append(smg_ad_btn.get_node("HBoxContainer/BtnLabel"))
	if shotgun_ad_btn and shotgun_ad_btn.has_node("HBoxContainer/BtnLabel"):
		labels.append(shotgun_ad_btn.get_node("HBoxContainer/BtnLabel"))
	
	for lbl in labels:
		if lbl != null: lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for img in imgs:
		if img != null: img.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	# === МАГИЯ АВТО-УГОНА ТЕКСТУР ИЗ ИНТЕРФЕЙСА ===
	if pistol_btn_img != null: img_green = pistol_btn_img.texture
	if smg_btn_img != null: img_purple = smg_btn_img.texture

	# Подключаем сигналы кнопок апгрейда кодом
	pistol_btn.pressed.connect(_on_pistol_clicked)
	smg_btn.pressed.connect(_on_smg_clicked)
	shotgun_btn.pressed.connect(_on_shotgun_clicked)
	
	# ПОДКЛЮЧАЕМ СИГНАЛЫ ДЛЯ НОВЫХ РЕКЛАМНЫХ КНОПОК
	if smg_ad_btn: smg_ad_btn.pressed.connect(_on_smg_ad_clicked)
	if shotgun_ad_btn: shotgun_ad_btn.pressed.connect(_on_shotgun_ad_clicked)
	
	# Подключаем клики по самим картинкам оружия
	pistol_img.pressed.connect(func(): equip_weapon(0))
	smg_img.pressed.connect(func(): equip_weapon(1))
	shotgun_img.pressed.connect(func(): equip_weapon(2))
	
	# Обновляем экран
	update_shop_ui()

# ГЛАВНАЯ ФУНКЦИЯ ОБНОВЛЕНИЯ ВСЕГО ИНТЕРФЕЙСА
# ГЛАВНАЯ ФУНКЦИЯ ОБНОВЛЕНИЯ ВСЕГО ИНТЕРФЕЙСА С ЛОКАЛИЗАЦИЕЙ
func update_shop_ui() -> void:
	# 1. Обновляем кошелек вверху экрана
	if green_label != null: green_label.text = ": " + str(SaveManager.crystals_green) + "   "
	if purple_label != null: purple_label.text = ": " + str(SaveManager.crystals_purple) + "   "
	if red_label != null: red_label.text = ": " + str(SaveManager.crystals_red)
	
	# 2. Обновляем ПИСТОЛЕТ
	if SaveManager.equipped_weapon == 0:
		pistol_lvl_label.text = tr("KEY_TAKEN") + "\n" + tr("KEY_UPGRADE").replace(": ", "") + " " + str(SaveManager.pistol_level)
	else:
		pistol_lvl_label.text = "\n" + tr("KEY_UPGRADE").replace(": ", "") + " " + str(SaveManager.pistol_level)
		
	var pistol_cost = SaveManager.pistol_level * 15
	if pistol_btn_label != null: pistol_btn_label.text = tr("KEY_UPGRADE") + str(pistol_cost) + " "
	
	# 3. Обновляем АВТОМАТ
	if not SaveManager.submachine_unlocked:
		smg_lvl_label.text = tr("KEY_LOCKED")
		if smg_btn_label != null: smg_btn_label.text = tr("KEY_OPEN") + "50 "
		if smg_btn_img and img_purple: smg_btn_img.texture = img_purple
		if smg_ad_btn: 
			smg_ad_btn.visible = true
			# 🔥 ФИКС: Код сам подставит "Получить за рекламу" на нужном языке!
			smg_ad_btn.text = tr("KEY_GET_VIA_AD") 
	else:
		if smg_ad_btn: smg_ad_btn.visible = false
		if SaveManager.equipped_weapon == 1:
			smg_lvl_label.text = tr("KEY_TAKEN") + "\n" + tr("KEY_UPGRADE").replace(": ", "") + " " + str(SaveManager.submachine_level)
		else:
			smg_lvl_label.text = "\n" + tr("KEY_UPGRADE").replace(": ", "") + " " + str(SaveManager.submachine_level)
			
		var smg_cost = SaveManager.submachine_level * 30
		if smg_btn_label != null: smg_btn_label.text = tr("KEY_UPGRADE") + str(smg_cost) + " "
		if smg_btn_img and img_green: smg_btn_img.texture = img_green
		
	# 4. Обновляем ДРОБОВИК
	if not SaveManager.shotgun_unlocked:
		shotgun_lvl_label.text = tr("KEY_LOCKED")
		if shotgun_btn_label != null: shotgun_btn_label.text = tr("KEY_OPEN") + "120 "
		if shotgun_btn_img and img_purple: shotgun_btn_img.texture = img_purple
		if shotgun_ad_btn: 
			shotgun_ad_btn.visible = true
			# 🔥 ФИКС: Код сам подставит "Получить за рекламу" на нужном языке!
			shotgun_ad_btn.text = tr("KEY_GET_VIA_AD") 
	else:
		if shotgun_ad_btn: shotgun_ad_btn.visible = false
		if SaveManager.equipped_weapon == 2:
			shotgun_lvl_label.text = tr("KEY_TAKEN") + "\n" + tr("KEY_UPGRADE").replace(": ", "") + " " + str(SaveManager.shotgun_level)
		else:
			shotgun_lvl_label.text = "\n" + tr("KEY_UPGRADE").replace(": ", "") + " " + str(SaveManager.shotgun_level)
			
		var shotgun_cost = SaveManager.shotgun_level * 60
		if shotgun_btn_label != null: shotgun_btn_label.text = tr("KEY_UPGRADE") + str(shotgun_cost) + " "
		if shotgun_btn_img and img_green: shotgun_btn_img.texture = img_green

# ЛОГИКА АПГРЕЙДОВ ПИСТОЛЕТА
func _on_pistol_clicked() -> void:
	var cost = SaveManager.pistol_level * 15
	if SaveManager.crystals_green >= cost:
		SaveManager.crystals_green -= cost
		SaveManager.pistol_level += 1
		SaveManager.save_game()
		update_shop_ui()

# КЛИК ПО КНОПКЕ КУПИТЬ АВТОМАТ (ЗА СИНИЕ КРИСТАЛЛЫ)
func _on_smg_clicked() -> void:
	if not SaveManager.submachine_unlocked:
		if SaveManager.crystals_purple >= 50:
			SaveManager.crystals_purple -= 50
			SaveManager.submachine_unlocked = true
			SaveManager.submachine_level = 1
			SaveManager.equipped_weapon = 1
			SaveManager.save_game()
			update_shop_ui()
	else:
		var cost = SaveManager.submachine_level * 30
		if SaveManager.crystals_green >= cost:
			SaveManager.crystals_green -= cost
			SaveManager.submachine_level += 1
			SaveManager.save_game()
			update_shop_ui()

# КЛИК ПО КНОПКЕ КУПИТЬ ДРОБОВИК (ЗА СИНИЕ КРИСТАЛЛЫ)
func _on_shotgun_clicked() -> void:
	if not SaveManager.shotgun_unlocked:
		if SaveManager.crystals_purple >= 120:
			SaveManager.crystals_purple -= 120
			SaveManager.shotgun_unlocked = true
			SaveManager.shotgun_level = 1
			SaveManager.equipped_weapon = 2
			SaveManager.save_game()
			update_shop_ui()
	else:
		var cost = SaveManager.shotgun_level * 60
		if SaveManager.crystals_green >= cost:
			SaveManager.crystals_green -= cost
			SaveManager.shotgun_level += 1
			SaveManager.save_game()
			update_shop_ui()

# 🔥 КЛИК ПО КНОПКЕ РЕКЛАМЫ АВТОМАТА (УЛЬТИМАТИВНЫЙ БРОНЕБОЙНЫЙ ВАРИАНТ)
func _on_smg_ad_clicked() -> void:
	# Если мы на ПК или на телефоне в APK — выдаём пушку СРАЗУ на месте БЕЗ посредников!
	if not JavaScriptBridge.has_method("eval"):
		print("🖥️ ТЕСТ МАГАЗИНА: Автовыдача SMG сработала напрямую!")
		unlock_weapon_via_ad("unlock_smg")
		return
		
	# Если игра запущена на Яндекс Играх в браузере — честно шлём запрос в SDK Яндекса
	var sdk = get_node_or_null("/root/YandexSDK")
	if sdk != null:
		sdk.show_reward_video("unlock_smg")

# 🔥 КЛИК ПО КНОПКЕ РЕКЛАМЫ ДРОБОВИКА (УЛЬТИМАТИВНЫЙ БРОНЕБОЙНЫЙ ВАРИАНТ)
func _on_shotgun_ad_clicked() -> void:
	# Если мы на ПК или на телефоне в APK — выдаём пушку СРАЗУ на месте БЕЗ посредников!
	if not JavaScriptBridge.has_method("eval"):
		print("🖥️ ТЕСТ МАГАЗИНА: Автовыдача Дробовика сработала напрямую!")
		unlock_weapon_via_ad("unlock_shotgun")
		return
		
	# Если игра запущена на Яндекс Играх в браузере — честно шлём запрос в SDK Яндекса
	var sdk = get_node_or_null("/root/YandexSDK")
	if sdk != null:
		sdk.show_reward_video("unlock_shotgun")

# === 🎯 ПРЯМАЯ ВЫДАЧИ ОРУЖИЯ (Срабатывает и от теста, и от реального Яндекса!) ===
func unlock_weapon_via_ad(id_action: String) -> void:
	if id_action == "unlock_smg" and not SaveManager.submachine_unlocked:
		SaveManager.submachine_unlocked = true
		SaveManager.submachine_level = 1
		SaveManager.equipped_weapon = 1
		SaveManager.save_game()
		update_shop_ui()
		print("🔓 АВТОМАТ УСПЕШНО ОТКРЫТ И ВЗЯТ В РУКИ!")
		
	elif id_action == "unlock_shotgun" and not SaveManager.shotgun_unlocked:
		SaveManager.shotgun_unlocked = true
		SaveManager.shotgun_level = 1
		SaveManager.equipped_weapon = 2
		SaveManager.save_game()
		update_shop_ui()
		print("🔓 ДРОБОВИК УСПЕШНО ОТКРЫТ И ВЗЯТ В РУКИ!")

# ФУНКЦИЯ ДЛЯ СМЕНЫ АКТИВНОГО ОРУЖИЯ
func equip_weapon(id: int) -> void:
	if id == 1 and not SaveManager.submachine_unlocked:
		return
	if id == 2 and not SaveManager.shotgun_unlocked:
		return
	SaveManager.equipped_weapon = id
	SaveManager.save_game()
	update_shop_ui()

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu.tscn")
