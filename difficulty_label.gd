


extends Label

func _ready() -> void:
	# Настраиваем приёмник: когда в SaveManager срабатывает сигнал обновления, 
	# этот узел автоматически поймает его и вызовет функцию смены текста!
	SaveManager.difficulty_updated.connect(_on_difficulty_updated)

func _on_difficulty_updated(text_to_show: String) -> void:
	# Мгновенно стираем буквы "ААА" и пишем новые тикающие цифры
	text = text_to_show
