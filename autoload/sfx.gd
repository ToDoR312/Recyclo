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
## SCÈNE : autoload/sfx.tscn (Music et 16 lecteurs dans Voices). Les bus « Musique » et
## « Effets » sont dans default_bus_layout.tres (onglet Audio, en bas de l'éditeur).
## Pour remplacer un son : remplacer le fichier .wav du même nom.
## ============================================================================

const MIN_GAP := 0.035       ## Secondes minimales entre deux lectures du même son.
const DIR := "res://assets/audio/"

var _next := 0
var _streams: Dictionary[String, AudioStream] = {}
var _last_time: Dictionary[String, float] = {}

@onready var _music: AudioStreamPlayer = $Music
@onready var _voices: Node = $Voices


func _ready() -> void:
	(_music.stream as AudioStreamOggVorbis).loop = true
	apply_volumes()
	_music.play()


func play(sound: String, pitch := 1.0, volume_db := 0.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_time.get(sound, -1.0) < MIN_GAP:
		return
	_last_time[sound] = now
	if not _streams.has(sound):
		_streams[sound] = load(DIR + sound + ".wav")
	var player: AudioStreamPlayer = _voices.get_child(_next)
	_next = (_next + 1) % _voices.get_child_count()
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
