extends Node

var audio_player: AudioStreamPlayer

func _ready() -> void:
	# Музыка не будет вставать на паузу вместе с игрой
	process_mode = PROCESS_MODE_ALWAYS
	
	# Код САМ создаёт плеер в памяти
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	
	# === 🔊 НАСТРОЙКА ГРОМКОСТИ: НА 70% ТИШЕ ===
	# -18.0 децибел идеально сделают музыку фоновым приятным треком.
	audio_player.volume_db = -18.0
	
	# Указываем точный путь к твоей песне
	var track = load("res://Audio/tony_music.mp3")
	
	if track != null:
		audio_player.stream = track
		
		# Включаем бесконечный повтор песни
		if audio_player.stream is AudioStreamMP3:
			audio_player.stream.loop = true
		
		# Запускаем музло!
		audio_player.play()

# === 🔥 ДОБАВЛЕНО ДЛЯ ТУМБЛЕРА МУЗЫКИ ===
# Эту функцию вызовет кнопка из меню, чтобы поставить трек на паузу или снять с неё
func toggle_mute(is_muted: bool) -> void:
	if audio_player != null:
		audio_player.stream_paused = is_muted
		print("🎵 Музыка поставлена на паузу: ", is_muted)

# Эта функция нужна кнопке при старте игры, чтобы сразу узнать, играет ли сейчас музыка
func is_music_paused() -> bool:
	if audio_player != null:
		return audio_player.stream_paused
	return false
