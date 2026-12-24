extends Node
## ============================================================================
## Sfx (autoload) : effets sonores et musique.
## ============================================================================
## Sfx.play("place")              joue assets/audio/place.wav
## Sfx.play("place", 1.2, -6.0)   20 % plus aigu, 6 dB moins fort
##
## Plusieurs lecteurs tournent à tour de rôle pour que les sons se superposent. Un
## même son est ignoré s'il vient d'être joué (MIN_GAP) : sans cela, dix machines
## synchronisées satureraient la sortie.
## Pour remplacer un son : remplacer le fichier .wav du même nom.
## ============================================================================

const VOICES := 16
const MIN_GAP := 0.035       ## Secondes minimales entre deux lectures du même son.
const DIR := "res://assets/audio/"

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _streams: Dictionary[String, AudioStream] = {}
var _last_time: Dictionary[String, float] = {}
var _music := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS       # le son continue pendant la pause
	for bus: String in ["Musique", "Effets"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.bus = "Effets"
		add_child(player)
		_players.append(player)
	_music.bus = "Musique"
	var stream: AudioStreamOggVorbis = load(DIR + "music.ogg")
	stream.loop = true
	_music.stream = stream
	add_child(_music)
	apply_volumes()
	_music.play()


func play(sound: String, pitch := 1.0, volume_db := 0.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_time.get(sound, -1.0) < MIN_GAP:
		return
	_last_time[sound] = now
	if not _streams.has(sound):
		_streams[sound] = load(DIR + sound + ".wav")
	var player := _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = _streams[sound]
	player.pitch_scale = pitch
	player.volume_db = volume_db
	player.play()


func apply_volumes() -> void:
	for pair: Array in [["Musique", "music"], ["Effets", "effects"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		var volume: float = SaveManager.get_setting(pair[1])
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))
		AudioServer.set_bus_mute(bus, volume <= 0.001)
