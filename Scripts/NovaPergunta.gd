extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	if cc.PerguntaNova == null:
		cc.newQuestion()
	$PerguntaHBox/AspectRatioContainer2/Pergunta/LineEdit.set_text(cc.PerguntaNova.enunciadoTexto)
	var NumAlternativas = cc.PerguntaNova.alternativasTexto.size()
	$AlternativasLabel.text = str("Alternativas adicionadas: " + str(NumAlternativas))
	if NumAlternativas < 1:
		$EtapaHBox2/AspectRatioContainer/EditarAlternativas.disabled = true
		$EtapaHBox2/AspectRatioContainer/EditarAlternativas.focus_mode = FOCUS_NONE
		$EtapaHBox/AspectRatioContainer3/BotaoSalvar.disabled = true
		$EtapaHBox/AspectRatioContainer3/BotaoSalvar.focus_mode = FOCUS_NONE
	else:
		$EtapaHBox2/AspectRatioContainer/EditarAlternativas.disabled = false
		$EtapaHBox2/AspectRatioContainer/EditarAlternativas.focus_mode = FOCUS_ALL
		$EtapaHBox/AspectRatioContainer3/BotaoSalvar.disabled = false
		$EtapaHBox/AspectRatioContainer3/BotaoSalvar.focus_mode = FOCUS_ALL


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

#	$TagsHBox.get_node("AspectRatioContainer2").get_child(0).get_child(0).set_text(tags)
