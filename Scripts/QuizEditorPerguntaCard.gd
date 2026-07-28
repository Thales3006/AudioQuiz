extends PanelContainer

signal delete_requested
signal media_requested(callback: Callable)

const AlternativaRowScene = preload("res://Scenes/QuizEditorAlternativaRow.tscn")

var _pergunta: Pergunta = null

func setup(pergunta: Pergunta) -> void:
	_pergunta = pergunta

func set_numero(n: int) -> void:
	%NumeroLabel.text = "Pergunta " + str(n)

func _ready() -> void:
	if _pergunta == null:
		_pergunta = Pergunta.new()
	_apply_card_style()
	_apply_button_styles()
	%EnunciadoEdit.text = _pergunta.enunciadoTexto
	_update_media_labels()
	for i in _pergunta.alternativasTexto.size():
		var correta := false
		if i < _pergunta.alternativasCorretas.size():
			correta = _pergunta.alternativasCorretas[i]
		var audio: AudioStream = null
		if i < _pergunta.alternativasAudios.size():
			audio = _pergunta.alternativasAudios[i]
		_add_alternativa_row(_pergunta.alternativasTexto[i], correta, audio)

func _apply_card_style() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.07, 0.32, 0.88)
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(0.97, 0.75, 0.1, 1)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.corner_radius_bottom_left = 12
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 16.0
	style.content_margin_bottom = 16.0
	add_theme_stylebox_override("panel", style)
	# White text on dark card
	%NumeroLabel.add_theme_color_override("font_color", Color(0.97, 0.78, 0.12, 1))
	$CardVBox/AlternativasLabel.add_theme_color_override("font_color", Color.WHITE)
	# Style the text edit field
	var field_style := StyleBoxFlat.new()
	field_style.bg_color = Color(0.28, 0.12, 0.46, 0.9)
	field_style.corner_radius_top_left = 6
	field_style.corner_radius_top_right = 6
	field_style.corner_radius_bottom_right = 6
	field_style.corner_radius_bottom_left = 6
	field_style.content_margin_left = 10.0
	field_style.content_margin_right = 10.0
	field_style.content_margin_top = 6.0
	field_style.content_margin_bottom = 6.0
	%EnunciadoEdit.add_theme_stylebox_override("normal", field_style)
	%EnunciadoEdit.add_theme_color_override("font_color", Color.WHITE)
	%EnunciadoEdit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))

func _apply_button_styles() -> void:
	# Yellow for standalone media buttons and add button
	_apply_yellow(%BotaoImagem)
	_apply_yellow($CardVBox/BotaoAdicionarAlternativa)
	# Audio slot: PanelContainer holds the background color
	_apply_empty_slot(%AudioSlot)
	# Inner slot buttons: transparent so slot color shows through
	for btn in [%BotaoReproduzirAudio, %BotaoAudio]:
		_apply_slot_btn(btn)
	_apply_slot_limpar_btn(%BotaoLimparAudio)
	# Red for delete button only
	var red := StyleBoxFlat.new()
	red.bg_color = Color(0.75, 0.15, 0.15, 1)
	red.corner_radius_top_left = 6
	red.corner_radius_top_right = 6
	red.corner_radius_bottom_right = 6
	red.corner_radius_bottom_left = 6
	red.content_margin_left = 8.0
	red.content_margin_right = 8.0
	red.content_margin_top = 6.0
	red.content_margin_bottom = 6.0
	$CardVBox/CardHeader/BotaoDeletar.add_theme_stylebox_override("normal", red)
	var rh := red.duplicate() as StyleBoxFlat
	rh.bg_color = Color(0.6, 0.1, 0.1, 1)
	$CardVBox/CardHeader/BotaoDeletar.add_theme_stylebox_override("hover", rh)
	$CardVBox/CardHeader/BotaoDeletar.add_theme_color_override("font_color", Color.WHITE)

func _apply_yellow(btn: Button) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.97, 0.78, 0.12, 1)
	s.corner_radius_top_left = 6
	s.corner_radius_top_right = 6
	s.corner_radius_bottom_right = 6
	s.corner_radius_bottom_left = 6
	s.content_margin_left = 12.0
	s.content_margin_right = 12.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", s)
	btn.add_theme_color_override("font_color", Color(0.22, 0.08, 0.35, 1))

func _make_slot_stylebox(filled: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	if filled:
		s.bg_color = Color(0.15, 0.62, 0.28, 1)
	else:
		s.bg_color = Color(0.22, 0.1, 0.38, 0.55)
		s.border_width_left = 2
		s.border_width_top = 2
		s.border_width_right = 2
		s.border_width_bottom = 2
		s.border_color = Color(0.55, 0.45, 0.75, 0.85)
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.corner_radius_bottom_left = 8
	return s

func _apply_empty_slot(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", _make_slot_stylebox(false))

func _apply_filled_slot(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", _make_slot_stylebox(true))

func _apply_slot_btn(btn: Button) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 4.0
	s.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", s)
	var h := StyleBoxFlat.new()
	h.bg_color = Color(1, 1, 1, 0.12)
	h.corner_radius_top_left = 6
	h.corner_radius_top_right = 6
	h.corner_radius_bottom_right = 6
	h.corner_radius_bottom_left = 6
	h.content_margin_left = 10.0
	h.content_margin_right = 10.0
	h.content_margin_top = 4.0
	h.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color.WHITE)

func _apply_slot_limpar_btn(btn: Button) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.75, 0.15, 0.15, 1)
	s.corner_radius_top_right = 6
	s.corner_radius_bottom_right = 6
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.6, 0.1, 0.1, 1)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color.WHITE)

func _update_media_labels() -> void:
	if _pergunta.enunciadoAudio != null:
		_apply_filled_slot(%AudioSlot)
		%BotaoReproduzirAudio.visible = true
		%BotaoLimparAudio.visible = true
	if _pergunta.enunciadoImagem != null:
		%BotaoImagem.text = "Imagem"

func _add_alternativa_row(texto: String = "", correta: bool = false, audio: AudioStream = null) -> void:
	var row := AlternativaRowScene.instantiate()
	row.delete_requested.connect(row.queue_free)
	row.audio_requested.connect(_on_row_audio_requested)
	%AlternativasContainer.add_child(row)
	row.setup(texto, correta, audio)

func collect_data() -> Pergunta:
	_pergunta.enunciadoTexto = %EnunciadoEdit.text.strip_edges()
	_pergunta.alternativasTexto.clear()
	_pergunta.alternativasCorretas.clear()
	_pergunta.alternativasAudios.clear()
	for row in %AlternativasContainer.get_children():
		var d: Dictionary = row.collect_data()
		_pergunta.alternativasTexto.append(d.texto)
		_pergunta.alternativasCorretas.append(d.correta)
		_pergunta.alternativasAudios.append(d.audio)
	return _pergunta

func _on_botao_deletar_pressed() -> void:
	delete_requested.emit()

func _on_botao_adicionar_alternativa_pressed() -> void:
	_add_alternativa_row()

func _on_row_audio_requested(callback: Callable) -> void:
	media_requested.emit(callback)

func _on_botao_audio_pressed() -> void:
	media_requested.emit(func(resource: Resource):
		_pergunta.enunciadoAudio = resource as AudioStream
		_apply_filled_slot(%AudioSlot)
		%BotaoReproduzirAudio.visible = true
		%BotaoLimparAudio.visible = true
	)

func _on_botao_reproduzir_audio_pressed() -> void:
	if _pergunta.enunciadoAudio:
		$AudioPlayer.stream = _pergunta.enunciadoAudio
		$AudioPlayer.play()

func _on_botao_limpar_audio_pressed() -> void:
	_pergunta.enunciadoAudio = null
	_apply_empty_slot(%AudioSlot)
	%BotaoReproduzirAudio.visible = false
	%BotaoLimparAudio.visible = false

func _on_botao_imagem_pressed() -> void:
	media_requested.emit(func(resource: Resource):
		_pergunta.enunciadoImagem = resource as Texture2D
		%BotaoImagem.text = "Imagem"
	)
