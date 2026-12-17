extends Control


func _ready():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").begin_scene()
	call_deferred("_focus_voltar")

func setPontuacao(pontos: int, total: int):
	$PontuacaoLabel.text = "[center]Sua pontuação:\n\n" + str(pontos) + " de " + str(total) + "[/center]"
	_announce_score(pontos, total)

func _announce_score(pontos: int, total: int) -> void:
	var audio = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	if not audio.soundOn:
		_focus_voltar()
		return
	audio.say_blocking("Tela de resultado. Ao centro aparece a sua pontuação. Na parte inferior há o botão Voltar, que retorna ao menu principal.")
	await audio.tts_finished
	if not is_instance_valid(self):
		return
	var phrase = "Quiz concluído. Sua pontuação foi: " + str(pontos) + " de " + str(total) + "."
	audio.say_blocking(phrase)
	await audio.tts_finished
	_focus_voltar()

func _focus_voltar() -> void:
	if not is_instance_valid(self):
		return
	$Voltar.grab_focus()
