extends Control


func _ready():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").begin_scene()

func setPontuacao(pontos:int, total:int):
	$PontuacaoLabel.text = "[center]Sua pontuação:\n\n" + str(pontos) + " de " + str(total) + "[/center]"
	var audio = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	audio.say("Quiz concluído. Pontuação: " + str(pontos) + " de " + str(total) + " perguntas.")
	call_deferred("_focus_voltar")

func _focus_voltar() -> void:
	var audio = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	if audio.tts_available:
		await audio.tts_finished
	if not is_instance_valid(self):
		return
	$Voltar.grab_focus()
