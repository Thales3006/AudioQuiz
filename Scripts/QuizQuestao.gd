extends Control


@export var somCorreto : AudioStream
@export var somErrado : AudioStream
@export var perguntasArray : Array[Pergunta]
@export var perguntaAtual : Pergunta
@export var pontuacao : int
@export var alternativaEscolhida : int

var _scene_token: int = 0
var _loading: bool = false
var _answering: bool = false
var _alt_playing: bool = false
var _question_playing: bool = false
var _playback_id: int = 0

func _ca() -> Node:
	return get_tree().get_root().get_child(0).get_node("ControladorAudio")

func setPerguntasArray(perguntasArrayNew:Array[Pergunta]):
	perguntasArray = perguntasArrayNew

func loadQuestion(pergunta:Pergunta):
	_answering = false
	_alt_playing = false
	_question_playing = true
	perguntaAtual = pergunta
	$PerguntaImagem/Texture.texture = pergunta.enunciadoImagem
	$PerguntaTextura/PerguntaLabel.text = pergunta.enunciadoTexto
	var ca = _ca()
	if pergunta.enunciadoAudio != null:
		ca.play(pergunta.enunciadoAudio)
	elif not pergunta.enunciadoTexto.is_empty():
		ca.say(pergunta.enunciadoTexto)
	for i in range($AlternativasContainer.get_child_count()):
		var btn = $AlternativasContainer.get_child(i)
		btn.visible = false
		btn.disabled = true
		btn.button_pressed = false
		btn.texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + ".png")
		btn.texture_pressed = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")
	for i in range(pergunta.alternativasTexto.size()):
		$AlternativasContainer.get_children()[i].visible = true
		$AlternativasContainer.get_children()[i].disabled = false
		$AlternativasContainer.get_children()[i].get_child(0).text = pergunta.alternativasTexto[i]
	alternativaEscolhida = 0
	_loading = true
	$AlternativasContainer.get_children()[0].button_pressed = true
	$AlternativasContainer.get_children()[0].grab_focus()
	_loading = false
	_playback_id += 1
	_play_after_question_async(pergunta, ca, _scene_token, true)

func _playback_still_valid(pergunta: Pergunta, ca: Node, token: int, pid: int) -> bool:
	return is_instance_valid(self) and perguntaAtual == pergunta and ca._scene_token == token and _playback_id == pid

func _has_image_description(pergunta: Pergunta) -> bool:
	return pergunta.imagemDescricaoAudio != null or not pergunta.imagemDescricaoTexto.is_empty()

func _play_after_question_async(pergunta: Pergunta, ca: Node, token: int, describe_image: bool = false) -> void:
	var pid := _playback_id
	if pergunta.enunciadoAudio != null:
		await ca.get_node("AudioStreamPlayer").finished
	elif not pergunta.enunciadoTexto.is_empty():
		await ca.tts_finished
	if not _playback_still_valid(pergunta, ca, token, pid):
		_question_playing = false
		return

	var has_img := _has_image_description(pergunta)

	# On the first read, describe the image right after the question, before the alternatives.
	if describe_image and has_img:
		ca.say("Ilustração da pergunta:")
		await ca.tts_finished
		if not _playback_still_valid(pergunta, ca, token, pid):
			_question_playing = false
			return
		if pergunta.imagemDescricaoAudio != null:
			ca.play(pergunta.imagemDescricaoAudio)
			await ca.get_node("AudioStreamPlayer").finished
		elif not pergunta.imagemDescricaoTexto.is_empty():
			ca.say(pergunta.imagemDescricaoTexto)
			await ca.tts_finished
		if not _playback_still_valid(pergunta, ca, token, pid):
			_question_playing = false
			return

	# Read every alternative in order: "Alternativa N" + its recorded audio/text.
	for i in range(pergunta.alternativasTexto.size()):
		ca.say("Alternativa " + str(i + 1))
		await ca.tts_finished
		if not _playback_still_valid(pergunta, ca, token, pid):
			_question_playing = false
			return
		await playsound(i, true)
		if not _playback_still_valid(pergunta, ca, token, pid):
			_question_playing = false
			return

	# Repeat the question before announcing the current selection.
	if pergunta.enunciadoAudio != null:
		ca.play(pergunta.enunciadoAudio)
		await ca.get_node("AudioStreamPlayer").finished
	elif not pergunta.enunciadoTexto.is_empty():
		ca.say(pergunta.enunciadoTexto)
		await ca.tts_finished
	if not _playback_still_valid(pergunta, ca, token, pid):
		_question_playing = false
		return

	await get_tree().create_timer(0.1).timeout
	if not _playback_still_valid(pergunta, ca, token, pid):
		_question_playing = false
		return

	ca.say("Você selecionou:")
	await ca.tts_finished
	if not _playback_still_valid(pergunta, ca, token, pid):
		_question_playing = false
		return
	await playsound(alternativaEscolhida, true)
	_question_playing = false


# Called when the node enters the scene tree for the first time.
func _ready():
	for btn in $AlternativasContainer.get_children():
		btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ca = _ca()
	_scene_token = ca.begin_scene()
	var cq = get_tree().get_root().get_child(0).get_node("ControladorQuiz")
	if cq.QuizSelecionado == null or cq.QuizSelecionado.perguntasArray.is_empty():
		ca.say("Este quiz não possui perguntas.")
		await get_tree().create_timer(2.0).timeout
		get_tree().get_root().get_child(0).get_node("ControladorMenus").add_child(
			load("res://Scenes/MainMenu.tscn").instantiate())
		queue_free()
		return
	perguntasArray = cq.QuizSelecionado.perguntasArray
	somCorreto = cq.QuizSelecionado.somCorreto
	somErrado = cq.QuizSelecionado.somErrado

	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var overlay_label := Label.new()
	overlay_label.text = "Aguarde as instruções...\n\nSetas cima e baixo para trocar de alternativa.\nEnter para responder.\nTecla F para repetir a pergunta."
	overlay_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	overlay_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_label.add_theme_font_size_override("font_size", 28)
	overlay.add_child(overlay_label)
	add_child(overlay)

	$ConfirmarBotao.visible = false
	$ConfirmarBotao.focus_mode = Control.FOCUS_NONE
	ca.say_blocking("Tela de pergunta. No topo aparece o enunciado e uma imagem de ilustração. Abaixo ficam as alternativas empilhadas na vertical.")
	await ca.tts_finished
	await get_tree().create_timer(0.3).timeout
	ca.say_blocking("Iniciando quiz.")
	await ca.tts_finished
	await get_tree().create_timer(0.2).timeout
	ca.say_blocking("Atenção para as instruções:")
	await ca.tts_finished
	await get_tree().create_timer(0.2).timeout
	ca.say_blocking("Setas cima e baixo para trocar de alternativa.")
	await ca.tts_finished
	await get_tree().create_timer(0.2).timeout
	ca.say_blocking("Enter para responder.")
	await ca.tts_finished
	await get_tree().create_timer(0.3).timeout
	ca.say_blocking("Tecla F para repetir a pergunta.")
	await ca.tts_finished

	overlay.queue_free()
	loadQuestion(perguntasArray[0])


func darFeedbackCorrreto():
	var ca = _ca()
	for i in range(perguntaAtual.alternativasTexto.size()):
		if perguntaAtual.alternativasCorretas[i]:
			$AlternativasContainer.get_child(i).texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")
	if somCorreto != null:
		ca.play(somCorreto)
		await ca.get_node("AudioStreamPlayer").finished
	ca.say("Parabéns! Você acertou!")
	pontuacao = pontuacao + 1


func darFeedbackErrado():
	var ca = _ca()
	$AlternativasContainer.get_child(alternativaEscolhida).texture_pressed = load("res://Assets/Elementos/alt" + str(alternativaEscolhida+1) + "R.png")

	if somErrado != null:
		ca.play(somErrado)
		await ca.get_node("AudioStreamPlayer").finished

	ca.say("Incorreto. A alternativa correta é:")
	await ca.tts_finished

	for i in range(perguntaAtual.alternativasTexto.size()):
		if perguntaAtual.alternativasCorretas[i]:
			$AlternativasContainer.get_child(i).texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")
			var audios = perguntaAtual.alternativasAudios
			if i < audios.size() and audios[i] != null:
				ca.play(audios[i])
				await ca.get_node("AudioStreamPlayer").finished
			elif not perguntaAtual.alternativasTexto[i].is_empty():
				ca.say(perguntaAtual.alternativasTexto[i])
				await ca.tts_finished


func corrigirSelecao():
	if _answering:
		return
	_answering = true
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
		loadQuestion(perguntasArray[nextIndex])
	else:
		print("fim questoes")
		get_tree().get_root().get_child(0).get_node("ControladorMenus").add_child(load("res://Scenes/Pontuacao.tscn").instantiate())
		get_tree().get_root().get_child(0).get_node("ControladorMenus").get_node("Pontuacao").setPontuacao(pontuacao, perguntasArray.size())
		get_tree().get_root().get_child(0).get_node("ControladorMenus").get_node("QuizQuestao").queue_free()

func reset():
	$PerguntaTextura/PerguntaLabel.grab_focus()
	for i in range(perguntaAtual.alternativasTexto.size()):
		$AlternativasContainer.get_child(i).button_pressed = false
		$AlternativasContainer.get_child(i).texture_normal = load("res://Assets/Elementos/alt" + str(i+1) + ".png")
		$AlternativasContainer.get_child(i).texture_pressed = load("res://Assets/Elementos/alt" + str(i+1) + "G.png")

func _on_pergunta_label_focus_entered():
	var ca = _ca()
	_question_playing = true
	_playback_id += 1
	if perguntaAtual.enunciadoAudio != null:
		ca.play(perguntaAtual.enunciadoAudio)
	elif not perguntaAtual.enunciadoTexto.is_empty():
		ca.say(perguntaAtual.enunciadoTexto)
	_play_after_question_async(perguntaAtual, ca, _scene_token)

func playsound(alternativaNmr: int, blocking: bool = false):
	if _loading or perguntaAtual == null:
		return
	var ca = _ca()
	var audios = perguntaAtual.alternativasAudios
	if blocking:
		_alt_playing = true
		if alternativaNmr < audios.size() and audios[alternativaNmr] != null:
			ca.play(audios[alternativaNmr])
			await ca.get_node("AudioStreamPlayer").finished
		elif not perguntaAtual.alternativasTexto[alternativaNmr].is_empty():
			ca.say(perguntaAtual.alternativasTexto[alternativaNmr])
			await ca.tts_finished
		_alt_playing = false
	else:
		ca.stop()
		if alternativaNmr < audios.size() and audios[alternativaNmr] != null:
			ca.play(audios[alternativaNmr])
		elif not perguntaAtual.alternativasTexto[alternativaNmr].is_empty():
			ca.say(perguntaAtual.alternativasTexto[alternativaNmr])

# Speaks "Você selecionou:" followed by the alternative's audio/text. Used on arrow-key
# navigation. Interruptible: each call bumps _playback_id so a rapid follow-up press cancels
# the pending "read the alternative" step of the previous call.
func announceSelection(alternativaNmr: int) -> void:
	if _loading or perguntaAtual == null:
		return
	var ca = _ca()
	ca.stop()
	_playback_id += 1
	var pid := _playback_id
	ca.say("Você selecionou:")
	_announce_selection_async(alternativaNmr, ca, pid)

func _announce_selection_async(alternativaNmr: int, ca: Node, pid: int) -> void:
	await ca.tts_finished
	if perguntaAtual == null or _playback_id != pid:
		return
	var audios = perguntaAtual.alternativasAudios
	if alternativaNmr < audios.size() and audios[alternativaNmr] != null:
		ca.play(audios[alternativaNmr])
	elif not perguntaAtual.alternativasTexto[alternativaNmr].is_empty():
		ca.say(perguntaAtual.alternativasTexto[alternativaNmr])

func atualizarAltSelecao(alternativaNmr:int):
	alternativaEscolhida = alternativaNmr


func _input(event: InputEvent) -> void:
	if perguntaAtual == null:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and not event.echo and event.pressed:
		if event.keycode == KEY_F:
			get_viewport().set_input_as_handled()
			if not _answering:
				_on_pergunta_label_focus_entered()
			return
	var is_nav = event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
	var is_lr = event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")
	var is_accept = event.is_action_pressed("ui_accept")
	if is_lr:
		get_viewport().set_input_as_handled()
		return
	if _answering or _alt_playing or _question_playing:
		if is_nav or is_accept:
			get_viewport().set_input_as_handled()
		return
	if is_accept:
		get_viewport().set_input_as_handled()
		corrigirSelecao()
		return
	if not is_nav:
		return
	var focused = get_viewport().gui_get_focus_owner()
	var children: Array = []
	for c in $AlternativasContainer.get_children():
		if c.visible and not c.disabled and c.focus_mode != FOCUS_NONE:
			children.append(c)
	if children.is_empty():
		return
	var idx = children.find(focused)
	if idx == -1:
		return
	var new_idx: int
	if event.is_action_pressed("ui_up"):
		new_idx = (idx - 1 + children.size()) % children.size()
	else:
		new_idx = (idx + 1) % children.size()
	var new_btn = children[new_idx]
	var real_idx = $AlternativasContainer.get_children().find(new_btn)
	new_btn.button_pressed = true
	new_btn.grab_focus()
	atualizarAltSelecao(real_idx)
	announceSelection(real_idx)
	get_viewport().set_input_as_handled()
