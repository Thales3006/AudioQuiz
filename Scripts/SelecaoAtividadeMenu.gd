extends Control

var pasta = "res://Resources/Atividades/"

func loadResources(pasta):
	var dir = DirAccess.open(pasta)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name == "." or file_name == "..":
				file_name = dir.get_next()
				continue
			if dir.current_is_dir():
				file_name = dir.get_next()
				continue
			if not file_name.ends_with(".tres"):
				file_name = dir.get_next()
				continue
			var resource = ResourceLoader.load(pasta + file_name)
			if resource == null or not resource is Atividade:
				push_warning("SelecaoAtividadeMenu: skipping non-Atividade resource: " + file_name)
				file_name = dir.get_next()
				continue
			get_tree().get_root().get_child(0).get_node("ControladorAudio").enqueue_loaded_atividade(resource)
			var newcontainer = load("res://Scenes/SelecaoQuizAtividadeContainer.tscn").instantiate()
			newcontainer.get_node("NomeQuiz").bbcode_text = resource.tituloTexto
			newcontainer.get_node("Imagem").texture = resource.capaImagem
			newcontainer.path = pasta + file_name
			newcontainer._cached_resource = resource
			if resource.tituloAudio is AudioStream:
				newcontainer.get_node("Titulo").stream = resource.tituloAudio
			if not resource.tagsTexto.is_empty():
				newcontainer.get_node("TagsQuiz").bbcode_text = ",".join(resource.tagsTexto)
			else:
				newcontainer.get_node("TagsQuiz").bbcode_text = " "
			$TextureRect/ScrollContainer/GridContainer.add_child(newcontainer)
			file_name = dir.get_next()
	else:
		push_warning("SelecaoAtividadeMenu: could not open directory: " + pasta)

func _ready():
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.begin_scene()
	ca.show_loading()
	call_deferred("_load_and_init")

func _load_and_init() -> void:
	loadResources(pasta)
	loadResources("user://Resources/Atividades/")
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.hide_loading()
	if $TextureRect/ScrollContainer/GridContainer.get_child_count() == 0:
		$Voltar.call_deferred("grab_focus")
	else:
		$TextureRect/ScrollContainer/GridContainer.get_child(0).get_node("Botao").call_deferred("grab_focus")
	call_deferred("_announce")

func _announce() -> void:
	var grid = $TextureRect/ScrollContainer/GridContainer
	var audio = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	audio.get_node("AudioStreamPlayer").stop()
	audio.say_blocking("Tela de seleção de atividade. As atividades aparecem em uma grade de três colunas; cada item mostra a imagem de capa e o título. Use as setas para navegar e Enter para começar. Na parte inferior há o botão Voltar.")
	await audio.tts_finished
	if not is_instance_valid(self):
		return
	if grid.get_child_count() > 0:
		audio.say("Selecione uma atividade para iniciar. Seleção atual:")
		if audio.tts_available:
			await audio.tts_finished
		if not is_instance_valid(self):
			return
		var titulo = grid.get_child(0).get_node("Titulo")
		if titulo.stream != null:
			audio.play(titulo.stream)
		else:
			audio.say(grid.get_child(0).get_node("NomeQuiz").get_parsed_text())
	else:
		audio.say("Selecione uma atividade para iniciar. Nenhuma atividade disponível.")
