extends Control

func _ready():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	if cc.AtividadeNova == null:
		cc.newAtividade()
	$PainelPrincipal/TituloLineEdit.text = cc.AtividadeNova.tituloTexto
	$PainelPrincipal/TagsLineEdit.text = ",".join(cc.AtividadeNova.tagsTexto)
	_carregar_quizzes()

func _carregar_quizzes():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	var quiz_vbox = $PainelPrincipal/QuizScrollContainer/QuizVBox
	for pasta in ["res://Resources/Quizes/", "user://Resources/Quizes/"]:
		var dir = DirAccess.open(pasta)
		if not dir:
			continue
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var path = pasta + file_name
				var resource = ResourceLoader.load(path)
				if resource is Quiz:
					var check = CheckBox.new()
					check.text = resource.tituloTexto if not resource.tituloTexto.is_empty() else file_name
					check.set_meta("quiz_path", path)
					for q in cc.AtividadeNova.quizArray:
						if q.resource_path == path:
							check.button_pressed = true
							break
					quiz_vbox.add_child(check)
			file_name = dir.get_next()

func _on_salvar_pressed():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	cc.AtividadeNova.tituloTexto = $PainelPrincipal/TituloLineEdit.text
	cc.AtividadeNova.tagsTexto.clear()
	for tag in $PainelPrincipal/TagsLineEdit.text.split(","):
		var t = tag.strip_edges()
		if not t.is_empty():
			cc.AtividadeNova.tagsTexto.append(t)
	cc.AtividadeNova.quizArray.clear()
	for check in $PainelPrincipal/QuizScrollContainer/QuizVBox.get_children():
		if check is CheckBox and check.button_pressed:
			var resource = ResourceLoader.load(check.get_meta("quiz_path"))
			if resource is Quiz:
				cc.AtividadeNova.quizArray.append(resource)
	cc.saveAtividade()
	var cm = get_tree().get_root().get_child(0).get_node("ControladorMenus")
	cm.add_child(load("res://Scenes/MainMenuEditor.tscn").instantiate())
	cm.get_node("NovaAtividade").queue_free()

func _on_voltar_pressed():
	var cm = get_tree().get_root().get_child(0).get_node("ControladorMenus")
	cm.add_child(load("res://Scenes/MainMenuEditor.tscn").instantiate())
	cm.get_node("NovaAtividade").queue_free()
