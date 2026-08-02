extends Node

@export var soundOn : bool

var volume_tts = 100
var volume_stream = 0
var tts_available: bool = false
var _scene_token: int = 0
var _locked: bool = false

var _tts_pid: int = -1
var _pending_wav_path: String = ""
var _pending_trim_prefix: bool = false
var _is_tts_playing: bool = false
var _binary: String = ""
var _model_path: String = ""
var _tokens_path: String = ""
var _espeak_data_dir: String = ""

# Background pre-warmer — fills cache for static phrases without blocking the game
var _prewarm_pid: int = -1
var _prewarm_path: String = ""
var _prewarm_queue: Array[String] = []
const _CACHE_DIR: String = "user://tts_cache/"

# All static phrases spoken by the app, ordered by how early they appear in a session
const _STATIC_PHRASES: Array[String] = [
	"Bem-vindo ao Áudio Quiz! Pressione Enter para começar.",
	"Bem-vindo ao Áudio Quiz. Aperte Enter para prosseguir, setas para mudar a seleção. Seleção atual: Iniciar.",
	"Seleção atual: Iniciar",
	"Abrindo menu principal",
	"Iniciar",
	"Selecionado: Iniciar",
	"Opções",
	"Selecionado: Opções",
	"Sobre",
	"Selecionado: Sobre",
	"Sair",
	"Saindo",
	"Selecione uma atividade para iniciar. Seleção atual:",
	"Selecione uma atividade para iniciar. Nenhuma atividade disponível.",
	"Selecione um quiz para iniciar. Seleção atual:",
	"Selecione um quiz para iniciar. Nenhum quiz disponível.",
	"Iniciando quiz. Setas cima e baixo para trocar de alternativa. Enter para responder.",
	"Parabéns! Você acertou!",
	"Incorreto. A alternativa correta é:",
	"Seleção atual:",
	"Este quiz não possui perguntas.",
	"Áudio ligado.",
	"Áudio desligado.",
	"Áudio ligado. Pressione para desligar.",
	"Áudio desligado. Pressione para ligar.",
	"Selecionado: Voltar",
	"Voltar",
	"Pressione Enter para voltar.",
	"Seleção atual: Escolher quiz.",
	"Escolher quiz",
	"Selecionado: Escolher atividade",
	"Escolher atividade",
	"Abrindo seleção de arquivo",
	"Escolher áudio do título",
	"Campo: título do quiz",
	"Volume da voz. Seta esquerda e direita para alterar.",
	"Volume dos efeitos. Seta esquerda e direita para alterar.",
	"0", "1", "2", "3", "4", "5",
]

signal tts_finished

func _ready():
	soundOn = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_CACHE_DIR))
	_resolve_paths()
	$AudioStreamPlayer.finished.connect(_on_audio_finished)
	print("TTS: ready via sherpa-onnx")
	if tts_available:
		call_deferred("_queue_prewarm")

func _resolve_paths() -> void:
	var os_name = OS.get_name()
	var ext = ".exe" if os_name == "Windows" else ""
	var platform = "windows" if os_name == "Windows" else "linux"
	var base: String
	if OS.has_feature("editor"):
		base = ProjectSettings.globalize_path("res://Tools")
	else:
		base = OS.get_executable_path().get_base_dir() + "/Tools"

	var so_dir    = base + "/sherpa-onnx"
	var model_dir = so_dir + "/models/vits-piper-pt_BR-faber-medium"
	_binary          = so_dir + "/" + platform + "/sherpa-onnx-offline-tts" + ext
	_model_path      = model_dir + "/pt_BR-faber-medium.onnx"
	_tokens_path     = model_dir + "/tokens.txt"
	_espeak_data_dir = model_dir + "/espeak-ng-data"

	tts_available = FileAccess.file_exists(_binary) and FileAccess.file_exists(_model_path)
	if not tts_available:
		push_warning("TTS: sherpa-onnx not found at: " + _binary)
	else:
		print("TTS: using binary: " + _binary)

func _queue_prewarm() -> void:
	for phrase in _STATIC_PHRASES:
		var norm := _normalize_tts(phrase)
		var cache_key = norm.md5_text()
		if not FileAccess.file_exists(ProjectSettings.globalize_path(_CACHE_DIR + cache_key + ".wav")):
			_prewarm_queue.append(phrase)
	_next_prewarm()

func _next_prewarm() -> void:
	if _prewarm_pid > 0 or _tts_pid > 0 or _is_tts_playing:
		return
	while not _prewarm_queue.is_empty():
		var text: String = _prewarm_queue.pop_front()
		var norm := _normalize_tts(text)
		var wav_path = ProjectSettings.globalize_path(_CACHE_DIR + norm.md5_text() + ".wav")
		if FileAccess.file_exists(wav_path):
			continue
		_prewarm_path = wav_path
		_prewarm_pid = OS.create_process(_binary, [
			"--vits-model=" + _model_path,
			"--vits-tokens=" + _tokens_path,
			"--vits-data-dir=" + _espeak_data_dir,
			"--vits-noise-scale=0",
			"--vits-noise-scale-w=0",
			"--output-filename=" + wav_path,
			norm
		])
		if _prewarm_pid > 0:
			print("TTS prewarm: " + text)
			return
		_prewarm_path = ""

func _kill_prewarm() -> void:
	if _prewarm_pid > 0:
		OS.kill(_prewarm_pid)
		_prewarm_pid = -1
		if _prewarm_path != "":
			DirAccess.remove_absolute(_prewarm_path)
		_prewarm_path = ""

func _process(_delta: float) -> void:
	if _tts_pid > 0 and not OS.is_process_running(_tts_pid):
		_tts_pid = -1
		if _pending_wav_path != "":
			var path = _pending_wav_path
			var do_trim := _pending_trim_prefix
			_pending_wav_path = ""
			_pending_trim_prefix = false
			_play_tts_wav(path, do_trim)
	if _prewarm_pid > 0 and not OS.is_process_running(_prewarm_pid):
		_prewarm_pid = -1
		_prewarm_path = ""
		_next_prewarm()

func _kill_tts_process() -> void:
	if _tts_pid > 0:
		OS.kill(_tts_pid)
		_tts_pid = -1
		if _pending_wav_path != "":
			DirAccess.remove_absolute(_pending_wav_path)
		_pending_wav_path = ""

func begin_scene() -> int:
	stop()
	_locked = false
	_scene_token += 1
	return _scene_token

func is_locked() -> bool:
	return _locked

func _normalize_tts(text: String) -> String:
	var t := text.strip_edges()
	if t.is_empty():
		return t
	# Force /kw/ for loanword "quiz"; espeak-ng silences 'u' in "qu" before i/e by pt-BR rules
	t = t.replace("Quiz", "Qüiz").replace("quiz", "qüiz")
	# Single isolated words suffer VITS attention dropout (first phoneme dropped/wrong).
	# Prepending "a " as one sentence gives the attention warmup context before the real word.
	# Multi-word phrases already have internal context; they must NOT get the prefix.
	if " " not in t:
		t = "a, " + t + ", tá"
	if not t[t.length() - 1] in [".", "!", "?", ",", ";", ":"]:
		t += "."
	return t

func tts_speak(text: String) -> void:
	_kill_prewarm()
	_kill_tts_process()
	if _is_tts_playing:
		$AudioStreamPlayer.stop()
		_is_tts_playing = false

	var norm := _normalize_tts(text)
	var cache_key = norm.md5_text()
	var wav_path = ProjectSettings.globalize_path(_CACHE_DIR + cache_key + ".wav")

	var trim_prefix := norm.begins_with("a,")
	if FileAccess.file_exists(wav_path):
		_play_tts_wav(wav_path, trim_prefix)
		return

	_pending_wav_path = wav_path
	_pending_trim_prefix = trim_prefix
	_tts_pid = OS.create_process(_binary, [
		"--vits-model=" + _model_path,
		"--vits-tokens=" + _tokens_path,
		"--vits-data-dir=" + _espeak_data_dir,
		"--vits-noise-scale=0",
		"--vits-noise-scale-w=0",
		"--output-filename=" + wav_path,
		norm
	])
	if _tts_pid < 0:
		push_warning("TTS: failed to launch sherpa-onnx-offline-tts")
		_pending_wav_path = ""
		tts_available = false
		if _locked:
			_locked = false
		tts_finished.emit()

func _play_tts_wav(wav_path: String, trim_prefix: bool = false) -> void:
	var stream = _load_wav_file(wav_path, trim_prefix)
	if stream == null:
		push_warning("TTS: failed to load WAV: " + wav_path)
		if _locked:
			_locked = false
		tts_finished.emit()
		return
	_is_tts_playing = true
	$AudioStreamPlayer.volume_db = linear_to_db(volume_tts / 100.0) if volume_tts > 0 else -80.0
	$AudioStreamPlayer.stream = stream
	$AudioStreamPlayer.play()

func _on_audio_finished() -> void:
	if _is_tts_playing:
		_is_tts_playing = false
		if _locked:
			_locked = false
		tts_finished.emit()
		call_deferred("_next_prewarm")

func _load_wav_file(path: String, trim_prefix: bool = false) -> AudioStreamWAV:
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var bytes = file.get_buffer(file.get_length())
	file = null

	var channels: int = 1
	var mix_rate: int = 22050
	var data: PackedByteArray

	# Walk RIFF chunks starting after the 12-byte RIFF/WAVE header
	var pos = 12
	while pos + 8 <= bytes.size():
		var chunk_id = bytes.slice(pos, pos + 4).get_string_from_ascii()
		var chunk_size = bytes.decode_u32(pos + 4)
		if chunk_id == "fmt ":
			channels = bytes.decode_u16(pos + 10)
			mix_rate  = bytes.decode_u32(pos + 12)
		elif chunk_id == "data":
			data = bytes.slice(pos + 8, pos + 8 + chunk_size)
			break
		pos += 8 + chunk_size

	if data.is_empty():
		return null

	var bytes_per_frame := (2 if channels == 2 else 1) * 2
	if trim_prefix:
		data = _trim_context_prefix(data, mix_rate, bytes_per_frame)
		data = _trim_context_suffix(data, mix_rate, bytes_per_frame)
	var pad_lead := PackedByteArray()
	pad_lead.resize(int(mix_rate * 0.08) * bytes_per_frame)
	var pad_tail := PackedByteArray()
	pad_tail.resize(int(mix_rate * 0.08) * bytes_per_frame)
	data = pad_lead + data + pad_tail

	var wav = AudioStreamWAV.new()
	wav.data = data
	wav.format = 1  # FORMAT_16_BIT
	wav.mix_rate = mix_rate
	wav.stereo = (channels == 2)
	return wav

func _wav_win_rms(data: PackedByteArray, offset: int, count: int, bpf: int) -> float:
	var sum_sq := 0.0
	var num := 0
	var n := 0
	while n < count and offset + n + 2 <= data.size():
		var s := data.decode_s16(offset + n)
		sum_sq += float(s) * float(s)
		num += 1
		n += bpf
	return sqrt(sum_sq / max(1, num))

func _wav_win_zc(data: PackedByteArray, offset: int, count: int, bpf: int) -> int:
	var zc := 0
	var prev := data.decode_s16(offset)
	var n := bpf
	while n < count and offset + n + 2 <= data.size():
		var s := data.decode_s16(offset + n)
		if (prev > 0 and s <= 0) or (prev < 0 and s >= 0):
			zc += 1
		prev = s
		n += bpf
	return zc

# Removes the "a " context prefix added by _normalize_tts() by detecting the word boundary
# after the "a" vowel. For plosive-initial words uses an energy drop (40% of "a" peak).
# For fricative-initial words (/s/, /z/) where energy stays high, falls back to ZC
# detection: fricatives have far more zero-crossings per window than the preceding vowel.
#
# Energy scan is limited to 80ms: the "a" prefix ends by ~50ms, so the boundary is at
# 50-80ms. A wider window picks up word-internal plosives (e.g. /p/ in "Opções") and
# trims mid-word rather than at the prefix boundary.
func _trim_context_prefix(data: PackedByteArray, mix_rate: int, bpf: int) -> PackedByteArray:
	var win_bytes := mix_rate / 100 * bpf  # 10 ms window
	if data.size() < win_bytes * 4:
		return data

	# Scan up to 200ms: "a," vowel can extend to ~100ms due to comma prosody,
	# comma pause ends by ~200ms; the actual word never starts before that.
	var energy_end := mini(data.size(), mix_rate * 25 / 100 * bpf)
	var peak := 0.0
	var i := 0
	while i + win_bytes <= energy_end:
		var r := _wav_win_rms(data, i, win_bytes, bpf)
		if r > peak:
			peak = r
		i += win_bytes

	if peak < 200.0:
		return data

	var threshold := peak * 0.4
	var found_peak := false
	i = 0
	while i + win_bytes <= energy_end:
		var r := _wav_win_rms(data, i, win_bytes, bpf)
		if not found_peak:
			if r >= threshold:
				found_peak = true
		elif r < threshold:
			return data.slice(i + win_bytes)
		i += win_bytes

	# ZC fallback for fricative-initial words: scan up to 120ms.
	# Sibilants (/s/ ~100+ ZC, /z/ ~50-80) onset before any word-internal plosive.
	if found_peak:
		var zc_end := mini(data.size(), mix_rate * 12 / 100 * bpf)
		i = 0
		while i + win_bytes <= zc_end:
			var r := _wav_win_rms(data, i, win_bytes, bpf)
			if r >= threshold and r < peak * 0.95:
				if _wav_win_zc(data, i, win_bytes, bpf) > 60:
					return data.slice(i)
			i += win_bytes

	return data

# Removes the " tá" context suffix added by _normalize_tts(). Scans backwards: skips
# trailing silence, then skips through the "tá" vowel content, and trims at the first
# near-silent window found — which is the word boundary gap before "tá".
# Scans last 500 ms so the "tá" vowel peak (~350 ms before end) is always in range.
func _trim_context_suffix(data: PackedByteArray, mix_rate: int, bpf: int) -> PackedByteArray:
	var win_bytes := mix_rate / 100 * bpf  # 10 ms window
	if data.size() < win_bytes * 4:
		return data

	var scan_start := maxi(0, data.size() - mix_rate / 2 * bpf)  # last 500 ms
	var peak := 0.0
	var i := scan_start
	while i + win_bytes <= data.size():
		var r := _wav_win_rms(data, i, win_bytes, bpf)
		if r > peak:
			peak = r
		i += win_bytes

	if peak < 200.0:
		return data

	var threshold := peak * 0.30

	# Phase 1: scan backwards to skip trailing silence and find the end of "tá" content.
	i = data.size() - win_bytes
	var found_content := false
	while i >= scan_start:
		if _wav_win_rms(data, i, win_bytes, bpf) >= threshold:
			found_content = true
			break
		i -= win_bytes

	if not found_content:
		return data

	# Phase 2: scan backwards through "tá" content. The first near-silent window
	# encountered is the word boundary gap before "tá" — trim there.
	while i >= scan_start:
		if _wav_win_rms(data, i, win_bytes, bpf) < threshold:
			return data.slice(0, i)
		i -= win_bytes

	return data

func say(text: String) -> void:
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
	_kill_tts_process()
	_is_tts_playing = false
	$AudioStreamPlayer.stop()

func play(stream: AudioStream) -> void:
	if stream == null or soundOn == false:
		return
	if _locked:
		return
	if stream.instantiate_playback() == null:
		return
	_kill_tts_process()
	_is_tts_playing = false
	$AudioStreamPlayer.volume_db = 0.0
	$AudioStreamPlayer.stop()
	$AudioStreamPlayer.stream = stream
	$AudioStreamPlayer.play()

func play_blocking(stream: AudioStream) -> void:
	if stream == null:
		return
	_locked = true
	_kill_tts_process()
	_is_tts_playing = false
	$AudioStreamPlayer.volume_db = 0.0
	$AudioStreamPlayer.stop()
	$AudioStreamPlayer.stream = stream
	$AudioStreamPlayer.play()
	await $AudioStreamPlayer.finished
	_locked = false
