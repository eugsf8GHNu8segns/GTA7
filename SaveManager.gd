extends Node
signal difficulty_updated(text_to_show: String)

# === 🏆 ДОБАВЛЕНО: РЕКОРД ВЫЖИВАНИЯ ===
var best_time: int = 0 # Рекорд выживания в секундах

# === 🔧 ДОБАВЛЕНО: ЧИТ НА СТАРТ С СЕСЯТОГО УРОВНЯ СЛОЖНОСТИ ===
var cheat_start_level_10: bool = false

# Путь к файлу保存ения в защищенной памяти устройства (работает и на ПК, и на Android/iOS)
const SAVE_PATH = "user://save_game.dat"

# Наш global кошелек и прогресс — ВСЁ СБРОШЕНО В СТАРТОВЫЙ НОЛЬ
var crystals_green: int = 0
var crystals_purple: int = 0
var crystals_red: int = 0

# Уровни оружия, которые открыл игрок
var pistol_level: int = 1
var submachine_unlocked: bool = false
var submachine_level: int = 0
var shotgun_unlocked: bool = false
var shotgun_level: int = 0

# --- КАКАЯ ПУШКА СЕЙЧАС ЭКИПИРОВАНА ---
# 0 - Пистолет, 1 - Автомат, 2 - Дробовик
var equipped_weapon: int = 0 

# ========================================================
# --- ДОБАВЛЕНО: УРОВНИ ПАССИВНЫХ НАВЫКОВ (ОТ 0 ДО 5) ---
# ========================================================
var piercing_level: int = 0      # 1. Сквозной выстрел (+1 пробитый враг за уровень)
var crit_level: int = 0          # 2. Критический шквал (+6% шанса за уровень)
var evasion_level: int = 0       # 3. Железная кожа (+6% шанса уклонения за уровень)
var speed_level: int = 0         # 4. Лёгкие ноги (+20 скорости бега за уровень)
var vampire_level: int = 0       # 5. Жажда крови (+1% хп при убийстве за уровень)
var gold_mine_level: int = 0     # 6. Золотая жила (+1 камушек при подборе за уровень)
var magnet_level: int = 0        # 7. 🔥 ДОБАВЛЕНО: Магнитный вакуум (Радиус сбора от 0 до 5)

func _ready() -> void:
	# Теперь игра просто честно загружает старые данные при запуске!
	load_game()

# ФУНКЦИЯ СОХРАНЕНИЯ (Записывает всё в память телефона/ПК)
func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		# Упаковываем все наши данные в один словарик
		var data = {
			"green": crystals_green,
			"purple": crystals_purple,
			"red": crystals_red,
			"pistol_lvl": pistol_level,
			"smg_open": submachine_unlocked,
			"smg_lvl": submachine_level,
			"shotgun_open": shotgun_unlocked,
			"shotgun_lvl": shotgun_level,
			"eq_weapon": equipped_weapon,
			
			# СОХРАНЯЕМ НАШИ НАВЫКИ
			"p_lvl": piercing_level,
			"c_lvl": crit_level,
			"e_lvl": evasion_level,
			"s_lvl": speed_level,
			"v_lvl": vampire_level,
			"g_lvl": gold_mine_level,
			
			# === 🔥 ЗАПИСЫВАЕМ НАШ НОВЫЙ НАВЫК МАГНИТА ===
			"m_lvl": magnet_level,
			
			# === 🏆 ЗАПИСЫВАЕМ РЕКОРД ВРЕМЕНИ НА ДИСК ===
			"best_t": best_time,
			
			# === 🔧 ЗАПИСЫВАЕМ СОСТОЯНИЕ ЧИТА НА ДИСК ===
			"cheat_lvl10": cheat_start_level_10
		}
		file.store_var(data)
		file.close()

# ФУНКЦИЯ ЗАГРУЗКИ (Читает данные при старте)
func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return # Если файла еще нет (первый запуск), просто выходим
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data = file.get_var()
		file.close()
		
		# Распаковываем данные обратно в переменные
		crystals_green = data.get("green", 0)
		crystals_purple = data.get("purple", 0)
		crystals_red = data.get("red", 0)
		pistol_level = data.get("pistol_lvl", 1)
		submachine_unlocked = data.get("smg_open", false)
		submachine_level = data.get("smg_lvl", 0)
		shotgun_unlocked = data.get("shotgun_open", false)
		shotgun_level = data.get("shotgun_lvl", 0)
		equipped_weapon = data.get("eq_weapon", 0) 
		
		# РАСПАКОВЫВАЕМ НАШИ НАВЫКИ (если их нет в старом файле, ставится дефолтный 0)
		piercing_level = data.get("p_lvl", 0)
		crit_level = data.get("c_lvl", 0)
		evasion_level = data.get("e_lvl", 0)
		speed_level = data.get("s_lvl", 0)
		vampire_level = data.get("v_lvl", 0)
		gold_mine_level = data.get("g_lvl", 0)
		
		# === 🔥 СЧИТЫВАЕМ НАШ НОВЫЙ НАВЫК МАГНИТА С ДИСКА ===
		magnet_level = data.get("m_lvl", 0)
		
		# === 🏆 СЧИТЫВАЕМ РЕКОРД ВРЕМЕНИ С ДИСКА ===
		best_time = data.get("best_t", 0)
		
		# === 🔧 СЧИТЫВАЕМ СОСТОЯНИЕ ЧИТА С ДИСКА ===
		cheat_start_level_10 = data.get("cheat_lvl10", false)
		
		print("--- СОХРАНЕНИЕ ЗАГРУЖЕНО! Кристаллы в банке: 🟢", crystals_green, " 🔵", crystals_purple, " 🔴", crystals_red, " | 🏆 Рекорд: ", best_time, "с | 🧲 Магнит: Ур. ", magnet_level)
