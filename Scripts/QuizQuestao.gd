extends Control


@export var somCorreto : AudioStream
@export var somErrado : AudioStream
@export var perguntasArray : Array[Pergunta]
@export var perguntaAtual : Pergunta
@export var pontuacao : int
@export var alternativaEscolhida : int

var _descricao_player: AudioStreamPlayer = null

func setPerguntasArray(perguntasArrayNew:Array[Pergunta]):
	perguntasArray = perguntasArrayNew

func loadQuestion(pergunta:Pergunta):
	if _descricao_player:
		_descricao_player.stop()
	perguntaAtual = pergunta
	$PerguntaImagem/Texture.texture = pergunta.enunciadoImagem
	$PerguntaTextura/PerguntaLabel.text = pergunta.enunciadoTexto
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.play(pergunta.enunciadoAudio)
	if pergunta.enunciadoImagem != null:
		var has_desc := pergunta.imagemDescricaoAudio != null or not pergunta.imagemDescricaoTexto.is_empty()
		if has_desc:
			_play_descricao_async(pergunta, ca)
	for botao in $AlternativasContainer.get_children():
		botao.visible = false
		botao.disabled = true
	reset()
	for i in range(pergunta.alternativasTexto.size()):
		$AlternativasContainer.get_children()[i].visible = true
		$AlternativasContainer.get_children()[i].disabled = false
		$AlternativasContainer.get_children()[i].get_child(0).text = pergunta.alternativasTexto[i]

func _play_descricao_async(pergunta: Pergunta, ca: Node) -> void:
	if pergunta.enunciadoAudio != null:
		await ca.get_node("AudioStreamPlayer").finished
	if not is_instance_valid(self) or perguntaAtual != pergunta:
		return
	if pergunta.imagemDescricaoAudio != null:
		_descricao_player.stream = pergunta.imagemDescricaoAudio
		_descricao_player.play()
	elif not pergunta.imagemDescricaoTexto.is_empty():
		ca.say(pergunta.imagemDescricaoTexto)
		

# Called when the node enters the scene tree for the first time.
func _ready():
	_descricao_player = AudioStreamPlayer.new()
	_descricao_player.name = "DescricaoAudioPlayer"
	add_child(_descricao_player)
	var cq = get_tree().get_root().get_child(0).get_node("ControladorQuiz")
	if cq.QuizSelecionado == null or cq.QuizSelecionado.perguntasArray.is_empty():
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Este quiz não possui perguntas.")
		await get_tree().create_timer(2.0).timeout
		get_tree().get_root().get_child(0).get_node("ControladorMenus").add_child(
			load("res://Scenes/MainMenu.tscn").instantiate())
		queue_free()
		return
	perguntasArray = cq.QuizSelecionado.perguntasArray
	somCorreto = cq.QuizSelecionado.somCorreto
	somErrado = cq.QuizSelecionado.somErrado
	await loadQuestion(perguntasArray[0])
	$PerguntaTextura/PerguntaLabel.grab_focus()


func darFeedbackCorrreto():
	
	for i in range(perguntaAtual.alternativasTexto.size()):
		if perguntaAtual.alternativasCorretas[i]:
			$AlternativasContainer.get_child(i).texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")
		
	get_tree().get_root().get_child(0).get_node("ControladorAudio").play(somCorreto)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Parabéns! Você acertou!")
	
	pontuacao = pontuacao + 1
	
	

func darFeedbackErrado():

	$AlternativasContainer.get_child(alternativaEscolhida).texture_pressed = load("res://Assets/Elementos/alt" + str(alternativaEscolhida+1) + "R.png")
	
	get_tree().get_root().get_child(0).get_node("ControladorAudio").play(somErrado)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Incorreto. A alternativa correta é:")
	
	for i in range(perguntaAtual.alternativasTexto.size()):
			if perguntaAtual.alternativasCorretas[i]:
				$AlternativasContainer.get_child(i).texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")
				await get_tree().get_root().get_child(0).get_node("ControladorAudio").play(perguntaAtual.alternativasAudios[i])
	

func corrigirSelecao():
	print($AlternativasContainer.get_children()[alternativaEscolhida].get_child(0).text)

	if perguntaAtual.alternativasCorretas[alternativaEscolhida] == true:
		await darFeedbackCorrreto()
	else:
		await darFeedbackErrado()
		
	print("corrigido")
	await get_tree().create_timer(3).timeout
	
	var i = perguntasArray.find(perguntaAtual)
	if i == -1:
		return
	var nextIndex = i + 1
	if nextIndex < perguntasArray.size():
		reset()
		loadQuestion(perguntasArray[nextIndex])
	else:
		print("fim questoes")
		get_tree().get_root().get_child(0).get_node("ControladorMenus").add_child(load("res://Scenes/Pontuacao.tscn").instantiate())
		get_tree().get_root().get_child(0).get_node("ControladorMenus").get_node("Pontuacao").setPontuacao(pontuacao, perguntasArray.size())
		get_tree().get_root().get_child(0).get_node("ControladorMenus").get_node("QuizQuestao").queue_free()
	
#func selecionarAlternativa(alternativaNmr:int):
#	alternativaEscolhida = alternativaNmr
#	print("alternativa escolhida: " + str(alternativaEscolhida))

func reset():
	$PerguntaTextura/PerguntaLabel.grab_focus()
	for i in range(perguntaAtual.alternativasTexto.size()):
#		if perguntaAtual.alternativasCorretas[i]:
			$AlternativasContainer.get_child(i).button_pressed = false
			$AlternativasContainer.get_child(i).texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + ".png")
			$AlternativasContainer.get_child(i).texture_pressed = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")

func _on_pergunta_label_focus_entered():
	_descricao_player.stop()
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.play(perguntaAtual.enunciadoAudio)
	if perguntaAtual.enunciadoImagem != null:
		var has_desc := perguntaAtual.imagemDescricaoAudio != null or not perguntaAtual.imagemDescricaoTexto.is_empty()
		if has_desc:
			_play_descricao_async(perguntaAtual, ca)
	
func playsound(alternativaNmr:int):
	get_tree().get_root().get_child(0).get_node("ControladorAudio").play(perguntaAtual.alternativasAudios[alternativaNmr])

func atualizarAltSelecao(alternativaNmr:int):
	alternativaEscolhida = alternativaNmr
