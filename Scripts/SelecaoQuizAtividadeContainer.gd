extends TextureRect

@export var path : String
@export var modo : String = "play"

func _ready():
	pass

func _on_botao_pressed():
	var cm = get_tree().get_root().get_child(0).get_node("ControladorMenus")
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.play($"Titulo".stream)

	match modo:
		"play":
			var resource = ResourceLoader.load(path)
			if resource is Quiz:
				get_tree().get_root().get_child(0).get_node("ControladorQuiz").QuizSelecionado = resource
			elif resource is Atividade and not resource.quizArray.is_empty() \
				and not resource.quizArray[0].perguntasArray.is_empty():
				get_tree().get_root().get_child(0).get_node("ControladorQuiz").QuizSelecionado = resource.quizArray[0]
			cm.add_child(load("res://Scenes/QuizQuestao.tscn").instantiate())
		"editar_quiz":
			var resource = ResourceLoader.load(path)
			if resource is Quiz:
				var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
				cc.QuizNovo = resource
				cc.QuizNovoPath = path
				var editor = load("res://Scenes/QuizEditor.tscn").instantiate()
				editor.setup(resource, path)
				cm.add_child(editor)
		"editar_atividade":
			var resource = ResourceLoader.load(path)
			if resource is Atividade:
				get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").AtividadeNova = resource
			cm.add_child(load("res://Scenes/NovaAtividade.tscn").instantiate())

	get_parent().get_parent().get_parent().get_parent().queue_free()
