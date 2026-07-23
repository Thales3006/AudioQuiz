extends Node

func _ready():
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		push_warning("TTS: FEATURE_TEXT_TO_SPEECH not available. On NixOS, ensure speech-dispatcher is running with espeak-ng.")
		return
	var voices = DisplayServer.tts_get_voices_for_language("pt")
	if voices.is_empty():
		push_warning("TTS: No Portuguese voices found. Run 'systemctl --user start speech-dispatcher' and ensure DefaultModule espeak-ng is set in ~/.config/speech-dispatcher/speechd.conf")
		return
	var voice_id = voices[0]
	DisplayServer.tts_speak("Olá, como vai você?", voice_id, 100)
	
#	# Say a longer sentence, and then interrupt it.
#	# Note that this method is asynchronous: execution proceeds to the next line immediately,
#	# before the voice finishes speaking.
#	var long_message = "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur"
#	DisplayServer.tts_speak(long_message, voice_id)
#
#	# Immediately stop the current text mid-sentence and say goodbye instead.
#	DisplayServer.tts_stop()
#	DisplayServer.tts_speak("Goodbye!", voice_id)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
