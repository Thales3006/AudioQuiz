extends TextureRect

@export var path : String
@export var modo : String = "play"
var _cached_resource: Resource = null

func _ready() -> void:
	if modo in ["editar_quiz", "editar_atividade"] and path.begins_with("user://"):
		var btn := Button.new()
		btn.text = "Excluir"
		btn.custom_minimum_size = Vector2(80, 28)
		btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		btn.offset_right = -8.0
		btn.offset_top = 8.0
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.75, 0.15, 0.15, 1)
		s.corner_radius_top_left = 6
		s.corner_radius_top_right = 6
		s.corner_radius_bottom_right = 6
		s.corner_radius_bottom_left = 6
		s.content_margin_left = 10.0
		s.content_margin_right = 10.0
		s.content_margin_top = 4.0
		s.content_margin_bottom = 4.0
		btn.add_theme_stylebox_override("normal", s)
		var h := s.duplicate() as StyleBoxFlat
		h.bg_color = Color(0.6, 0.1, 0.1, 1)
		btn.add_theme_stylebox_override("hover", h)
		btn.add_theme_stylebox_override("pressed", h)
		btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(_on_delete_pressed)
		add_child(btn)

func _on_delete_pressed() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	queue_free()

func _on_botao_pressed():
	call_deferred("_do_navigate")

func _do_navigate():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").stop()
	var cm = get_tree().get_root().get_child(0).get_node("ControladorMenus")
	var resource = _cached_resource if _cached_resource != null else ResourceLoader.load(path)

	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	match modo:
		"play":
			if resource is Quiz:
				get_tree().get_root().get_child(0).get_node("ControladorQuiz").QuizSelecionado = resource
				ca.prewarm_quiz(resource)
			elif resource is Atividade and not resource.quizArray.is_empty() \
				and not resource.quizArray[0].perguntasArray.is_empty():
				get_tree().get_root().get_child(0).get_node("ControladorQuiz").QuizSelecionado = resource.quizArray[0]
				ca.prewarm_quiz(resource.quizArray[0])
			cm.add_child(load("res://Scenes/QuizQuestao.tscn").instantiate())
		"editar_quiz":
			if resource is Quiz:
				var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
				cc.QuizNovo = resource
				cc.QuizNovoPath = path
				var scene: PackedScene
				if ResourceLoader.load_threaded_get_status("res://Scenes/QuizEditor.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
					scene = ResourceLoader.load_threaded_get("res://Scenes/QuizEditor.tscn")
				else:
					scene = load("res://Scenes/QuizEditor.tscn")
				var editor = scene.instantiate()
				editor.setup(resource, path)
				cm.add_child(editor)
		"editar_atividade":
			if resource is Atividade:
				get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").AtividadeNova = resource
			cm.add_child(load("res://Scenes/NovaAtividade.tscn").instantiate())

	get_parent().get_parent().get_parent().get_parent().queue_free()
