extends Node

@export var soundOn : bool

var volume_tts = 100
var volume_stream = 0
var tts_available: bool = false
var _espeak_pid: int = -1

func _ready():
	soundOn = true
	# Use espeak-ng directly: no daemon needed, available in the nix dev shell.
	# Setting tts_available here (not in a deferred timer) so TTS works from the very first scene.
	tts_available = true
	print("TTS: ready via espeak-ng")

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
	if soundOn or text == "Áudio desligado.":
		print("tts: " + text)
		tts_speak(text)

func stop() -> void:
	if _espeak_pid > 0:
		OS.kill(_espeak_pid)
		_espeak_pid = -1
	$AudioStreamPlayer.stop()

func play(stream):
	if stream == null or soundOn == false:
		return
	if stream.instantiate_playback() == null:
		return
	if _espeak_pid > 0:
		OS.kill(_espeak_pid)
		_espeak_pid = -1
	$AudioStreamPlayer.stop()
	$AudioStreamPlayer.stream = stream
	$AudioStreamPlayer.play()
