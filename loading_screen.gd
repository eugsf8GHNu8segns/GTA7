extends Control

# Укажи точный путь к файлу твоего уровня, который нужно загрузить
var target_scene_path: String = "res://level.scn"

func _ready() -> void:
	# Даём команду движку: "Начинай фоном считывать файлы уровня в оперативку"
	ResourceLoader.load_threaded_request(target_scene_path)

func _process(_delta: float) -> void:
	# Каждый кадр проверяем, на каком этапе загрузка
	var progress = []
	var status = ResourceLoader.load_threaded_get_status(target_scene_path, progress)
	
	# Если статус равен 3 (THREAD_LOAD_LOADED) — значит, уровень полностью готов!
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		# Забираем готовый уровень из памяти
		var new_scene = ResourceLoader.load_threaded_get(target_scene_path)
		# Мгновенно переключаем игру на этот уровень без тормозов
		get_tree().change_scene_to_packed(new_scene)
