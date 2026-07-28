extends Control

func _ready():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	if cc.AtividadeNova == null:
		cc.newAtividade()
	$PainelPrincipal/TituloLineEdit.text = cc.AtividadeNova.tituloTexto
	$PainelPrincipal/TagsLineEdit.text = ",".join(cc.AtividadeNova.tagsTexto)
	_carregar_quizzes()
	_apply_styles()

func _apply_styles() -> void:
	var lucky := load("res://Assets/Fonte/LuckiestGuy-Regular.ttf") as FontFile
	var pp := $PainelPrincipal

	# Draw the card rect 24px wider and 20px taller than the VBox on each side,
	# so the content starts 24/20px inside the card border.
	var card_style := _make_card_stylebox()
	var pad := Vector2(24.0, 20.0)
	pp.connect("draw", func():
		card_style.draw(pp.get_canvas_item(), Rect2(-pad, pp.size + pad * 2.0))
	)
	pp.queue_redraw()

	# Section heading: yellow + LuckiestGuy
	var titulo_lbl := $PainelPrincipal/TituloLabel as Label
	titulo_lbl.text = "Editor de Atividade"
	titulo_lbl.add_theme_font_override("font", lucky)
	titulo_lbl.add_theme_font_size_override("font_size", 20)
	titulo_lbl.add_theme_color_override("font_color", Color(0.97, 0.78, 0.12, 1))

	# Other labels: white
	for lbl in [$PainelPrincipal/TagsLabel, $PainelPrincipal/QuizzesLabel] as Array[Label]:
		lbl.add_theme_color_override("font_color", Color.WHITE)

	# Input fields: lighter purple bg, white text
	var field_style := _make_field_stylebox()
	for edit in [$PainelPrincipal/TituloLineEdit, $PainelPrincipal/TagsLineEdit] as Array[LineEdit]:
		edit.add_theme_stylebox_override("normal", field_style)
		edit.add_theme_stylebox_override("focus", field_style)
		edit.add_theme_color_override("font_color", Color.WHITE)
		edit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))

	# Buttons: both yellow
	_apply_yellow_btn($PainelPrincipal/BotoesHBox/SalvarBotao as Button, lucky)
	_apply_yellow_btn($PainelPrincipal/BotoesHBox/VoltarBotao as Button, lucky)

func _make_card_stylebox() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.18, 0.07, 0.32, 0.88)
	s.border_width_left = 3
	s.border_width_top = 3
	s.border_width_right = 3
	s.border_width_bottom = 3
	s.border_color = Color(0.97, 0.75, 0.1, 1)
	s.corner_radius_top_left = 12
	s.corner_radius_top_right = 12
	s.corner_radius_bottom_right = 12
	s.corner_radius_bottom_left = 12
	s.content_margin_left = 24.0
	s.content_margin_right = 24.0
	s.content_margin_top = 20.0
	s.content_margin_bottom = 20.0
	return s

func _make_field_stylebox() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.28, 0.12, 0.46, 0.9)
	s.corner_radius_top_left = 6
	s.corner_radius_top_right = 6
	s.corner_radius_bottom_right = 6
	s.corner_radius_bottom_left = 6
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	return s

func _apply_yellow_btn(btn: Button, lucky: FontFile) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.97, 0.78, 0.12, 1)
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.corner_radius_bottom_left = 8
	s.content_margin_left = 16.0
	s.content_margin_right = 16.0
	s.content_margin_top = 10.0
	s.content_margin_bottom = 10.0
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.95, 0.68, 0.05, 1)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color(0.18, 0.06, 0.30, 1))
	btn.add_theme_font_override("font", lucky)
	btn.add_theme_font_size_override("font_size", 18)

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
					check.add_theme_color_override("font_color", Color.WHITE)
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
