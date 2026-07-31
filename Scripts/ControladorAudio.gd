extends Node

@export var soundOn : bool

var volume_tts = 100
var volume_stream = 0
var tts_available: bool = false
var _espeak_pid: int = -1
var _scene_token: int = 0
var _locked: bool = false

signal tts_finished

func _ready():
	soundOn = true
	tts_available = true
	print("TTS: ready via espeak-ng")

func _process(_delta: float) -> void:
	if _espeak_pid > 0 and not OS.is_process_running(_espeak_pid):
		_espeak_pid = -1
		if _locked:
			_locked = false
		tts_finished.emit()

func begin_scene() -> int:
	stop()
	_locked = false
	_scene_token += 1
	return _scene_token

func is_locked() -> bool:
	return _locked

func tts_speak(text):
	if _espeak_pid > 0:
		OS.kill(_espeak_pid)
		_espeak_pid = -1
	_espeak_pid = OS.create_process("espeak-ng", ["-v", "pt-br", "-s", "160", "-a", str(volume_tts), text])
	if _espeak_pid < 0:
		push_warning("TTS: espeak-ng not found in PATH. Run Godot from inside 'nix develop'.")
		tts_available = false

func say(text):
	if not tts_available:
		return
	if _locked:
		return
	if soundOn or text == "Áudio desligado.":
		print("tts: " + text)
		tts_speak(text)

func say_blocking(text: String) -> void:
	if not tts_available:
		return
	_locked = true
	print("tts (blocking): " + text)
	tts_speak(text)

func stop() -> void:
	if _espeak_pid > 0:
		OS.kill(_espeak_pid)
		_espeak_pid = -1
	$AudioStreamPlayer.stop()

func play(stream):
	if stream == null or soundOn == false:
		return
	if _locked:
		return
	if stream.instantiate_playback() == null:
		return
	if _espeak_pid > 0:
		OS.kill(_espeak_pid)
		_espeak_pid = -1
	$AudioStreamPlayer.stop()
	$AudioStreamPlayer.stream = stream
	$AudioStreamPlayer.play()

func play_blocking(stream: AudioStream) -> void:
	if stream == null:
		return
	_locked = true
	if _espeak_pid > 0:
		OS.kill(_espeak_pid)
		_espeak_pid = -1
	$AudioStreamPlayer.stop()
	$AudioStreamPlayer.stream = stream
	$AudioStreamPlayer.play()
	await $AudioStreamPlayer.finished
	_locked = false
