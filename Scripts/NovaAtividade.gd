extends Control

var _field_normal_style: StyleBoxFlat = null
var _field_error_style: StyleBoxFlat = null
var _notification: Control = null
var _titulo_error: Label = null
var _tags_error: Label = null

func _ready():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	if cc.AtividadeNova == null:
		cc.newAtividade()
	$PainelPrincipal/TituloLineEdit.text = cc.AtividadeNova.tituloTexto
	$PainelPrincipal/TagsLineEdit.text = ",".join(cc.AtividadeNova.tagsTexto)
	_carregar_quizzes()
	_apply_styles()
	_titulo_error = Label.new()
	_titulo_error.text = "título não pode estar vazio"
	_titulo_error.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1))
	_titulo_error.add_theme_font_size_override("font_size", 11)
	_titulo_error.visible = false
	var titulo_edit := $PainelPrincipal/TituloLineEdit as LineEdit
	titulo_edit.get_parent().add_child(_titulo_error)
	titulo_edit.get_parent().move_child(_titulo_error, titulo_edit.get_index() + 1)
	titulo_edit.focus_exited.connect(_on_titulo_focus_exited)
	_tags_error = Label.new()
	_tags_error.text = "adicione pelo menos uma tag"
	_tags_error.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1))
	_tags_error.add_theme_font_size_override("font_size", 11)
	_tags_error.visible = false
	var tags_edit := $PainelPrincipal/TagsLineEdit as LineEdit
	tags_edit.get_parent().add_child(_tags_error)
	tags_edit.get_parent().move_child(_tags_error, tags_edit.get_index() + 1)
	tags_edit.focus_exited.connect(_on_tags_focus_exited)
	$PainelPrincipal/TituloLineEdit.call_deferred("grab_focus")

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
	_field_normal_style = _make_field_stylebox()
	var field_style := _field_normal_style
	for edit in [$PainelPrincipal/TituloLineEdit, $PainelPrincipal/TagsLineEdit] as Array[LineEdit]:
		edit.add_theme_stylebox_override("normal", field_style)
		edit.add_theme_stylebox_override("focus", field_style)
		edit.add_theme_color_override("font_color", Color.WHITE)
		edit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))
	_field_error_style = _field_normal_style.duplicate() as StyleBoxFlat
	_field_error_style.border_width_left = 2
	_field_error_style.border_width_top = 2
	_field_error_style.border_width_right = 2
	_field_error_style.border_width_bottom = 2
	_field_error_style.border_color = Color(0.85, 0.15, 0.15, 1)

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

func _has_valid_tags(raw: String) -> bool:
	for t in raw.split(","):
		if not t.strip_edges().is_empty():
			return true
	return false

func _on_titulo_focus_exited() -> void:
	var titulo_edit := $PainelPrincipal/TituloLineEdit as LineEdit
	if titulo_edit.text.strip_edges().is_empty():
		titulo_edit.add_theme_stylebox_override("normal", _field_error_style)
		titulo_edit.add_theme_stylebox_override("focus", _field_error_style)
		_titulo_error.visible = true
	else:
		titulo_edit.add_theme_stylebox_override("normal", _field_normal_style)
		titulo_edit.add_theme_stylebox_override("focus", _field_normal_style)
		_titulo_error.visible = false

func _on_tags_focus_exited() -> void:
	var tags_edit := $PainelPrincipal/TagsLineEdit as LineEdit
	if not _has_valid_tags(tags_edit.text):
		tags_edit.add_theme_stylebox_override("normal", _field_error_style)
		tags_edit.add_theme_stylebox_override("focus", _field_error_style)
		_tags_error.visible = true
	else:
		tags_edit.add_theme_stylebox_override("normal", _field_normal_style)
		tags_edit.add_theme_stylebox_override("focus", _field_normal_style)
		_tags_error.visible = false

func _validate() -> Array[String]:
	var errors: Array[String] = []
	var titulo_edit := $PainelPrincipal/TituloLineEdit as LineEdit
	if titulo_edit.text.strip_edges().is_empty():
		errors.append("Título da atividade está vazio")
		titulo_edit.add_theme_stylebox_override("normal", _field_error_style)
		titulo_edit.add_theme_stylebox_override("focus", _field_error_style)
		_titulo_error.visible = true
	else:
		titulo_edit.add_theme_stylebox_override("normal", _field_normal_style)
		titulo_edit.add_theme_stylebox_override("focus", _field_normal_style)
		_titulo_error.visible = false
	var tags_edit := $PainelPrincipal/TagsLineEdit as LineEdit
	if not _has_valid_tags(tags_edit.text):
		errors.append("Adicione pelo menos uma tag")
		tags_edit.add_theme_stylebox_override("normal", _field_error_style)
		tags_edit.add_theme_stylebox_override("focus", _field_error_style)
		_tags_error.visible = true
	else:
		tags_edit.add_theme_stylebox_override("normal", _field_normal_style)
		tags_edit.add_theme_stylebox_override("focus", _field_normal_style)
		_tags_error.visible = false
	var any_checked := false
	for child in $PainelPrincipal/QuizScrollContainer/QuizVBox.get_children():
		if child is CheckBox and child.button_pressed:
			any_checked = true
			break
	if not any_checked:
		errors.append("Selecione pelo menos um quiz para a atividade")
	return errors

func _show_toast(errors: Array[String]) -> void:
	if is_instance_valid(_notification):
		_notification.queue_free()
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.07, 0.32, 0.97)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.97, 0.75, 0.1, 1)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_right = 10
	style.corner_radius_bottom_left = 10
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size = Vector2(280, 0)
	var title_lbl := Label.new()
	title_lbl.text = "Erros de validação"
	title_lbl.add_theme_color_override("font_color", Color(0.97, 0.78, 0.12, 1))
	title_lbl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(title_lbl)
	var errors_lbl := Label.new()
	var lines: PackedStringArray = []
	for e in errors:
		lines.append("• " + e)
	errors_lbl.text = "\n".join(lines)
	errors_lbl.add_theme_color_override("font_color", Color.WHITE)
	errors_lbl.add_theme_font_size_override("font_size", 12)
	errors_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(errors_lbl)
	panel.add_child(vbox)
	panel.anchor_left = 1.0
	panel.anchor_top = 1.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_right = -16.0
	panel.offset_bottom = -16.0
	panel.modulate.a = 0.0
	add_child(panel)
	_notification = panel
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.2)
	tween.tween_interval(4.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(panel.queue_free)

func _on_salvar_pressed():
	var errors := _validate()
	if not errors.is_empty():
		_show_toast(errors)
		return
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
