extends PanelContainer

signal delete_requested
signal media_requested(callback: Callable)

const AlternativaRowScene = preload("res://Scenes/QuizEditorAlternativaRow.tscn")

var _pergunta: Pergunta = null
var _enunciado_error: Label = null
var _alternativas_error: Label = null

static var _s_card: StyleBoxFlat = null
static var _s_field: StyleBoxFlat = null
static var _s_yellow: StyleBoxFlat = null
static var _s_slot_empty: StyleBoxFlat = null
static var _s_slot_filled: StyleBoxFlat = null
static var _s_slot_btn_n: StyleBoxFlat = null
static var _s_slot_btn_h: StyleBoxFlat = null
static var _s_limpar_n: StyleBoxFlat = null
static var _s_limpar_h: StyleBoxFlat = null
static var _s_delete_n: StyleBoxFlat = null
static var _s_delete_h: StyleBoxFlat = null
static var _s_field_error: StyleBoxFlat = null

static func _ensure_styles() -> void:
	if _s_card != null:
		return
	_s_card = StyleBoxFlat.new()
	_s_card.bg_color = Color(0.18, 0.07, 0.32, 0.88)
	_s_card.border_width_left = 3
	_s_card.border_width_top = 3
	_s_card.border_width_right = 3
	_s_card.border_width_bottom = 3
	_s_card.border_color = Color(0.97, 0.75, 0.1, 1)
	_s_card.corner_radius_top_left = 12
	_s_card.corner_radius_top_right = 12
	_s_card.corner_radius_bottom_right = 12
	_s_card.corner_radius_bottom_left = 12
	_s_card.content_margin_left = 16.0
	_s_card.content_margin_right = 16.0
	_s_card.content_margin_top = 16.0
	_s_card.content_margin_bottom = 16.0

	_s_field = StyleBoxFlat.new()
	_s_field.bg_color = Color(0.28, 0.12, 0.46, 0.9)
	_s_field.corner_radius_top_left = 6
	_s_field.corner_radius_top_right = 6
	_s_field.corner_radius_bottom_right = 6
	_s_field.corner_radius_bottom_left = 6
	_s_field.content_margin_left = 10.0
	_s_field.content_margin_right = 10.0
	_s_field.content_margin_top = 6.0
	_s_field.content_margin_bottom = 6.0

	_s_yellow = StyleBoxFlat.new()
	_s_yellow.bg_color = Color(0.97, 0.78, 0.12, 1)
	_s_yellow.corner_radius_top_left = 6
	_s_yellow.corner_radius_top_right = 6
	_s_yellow.corner_radius_bottom_right = 6
	_s_yellow.corner_radius_bottom_left = 6
	_s_yellow.content_margin_left = 12.0
	_s_yellow.content_margin_right = 12.0
	_s_yellow.content_margin_top = 6.0
	_s_yellow.content_margin_bottom = 6.0

	_s_slot_empty = StyleBoxFlat.new()
	_s_slot_empty.bg_color = Color(0.22, 0.1, 0.38, 0.55)
	_s_slot_empty.border_width_left = 2
	_s_slot_empty.border_width_top = 2
	_s_slot_empty.border_width_right = 2
	_s_slot_empty.border_width_bottom = 2
	_s_slot_empty.border_color = Color(0.55, 0.45, 0.75, 0.85)
	_s_slot_empty.corner_radius_top_left = 8
	_s_slot_empty.corner_radius_top_right = 8
	_s_slot_empty.corner_radius_bottom_right = 8
	_s_slot_empty.corner_radius_bottom_left = 8

	_s_slot_filled = StyleBoxFlat.new()
	_s_slot_filled.bg_color = Color(0.15, 0.62, 0.28, 1)
	_s_slot_filled.corner_radius_top_left = 8
	_s_slot_filled.corner_radius_top_right = 8
	_s_slot_filled.corner_radius_bottom_right = 8
	_s_slot_filled.corner_radius_bottom_left = 8

	_s_slot_btn_n = StyleBoxFlat.new()
	_s_slot_btn_n.bg_color = Color(0, 0, 0, 0)
	_s_slot_btn_n.content_margin_left = 10.0
	_s_slot_btn_n.content_margin_right = 10.0
	_s_slot_btn_n.content_margin_top = 4.0
	_s_slot_btn_n.content_margin_bottom = 4.0

	_s_slot_btn_h = StyleBoxFlat.new()
	_s_slot_btn_h.bg_color = Color(1, 1, 1, 0.12)
	_s_slot_btn_h.corner_radius_top_left = 6
	_s_slot_btn_h.corner_radius_top_right = 6
	_s_slot_btn_h.corner_radius_bottom_right = 6
	_s_slot_btn_h.corner_radius_bottom_left = 6
	_s_slot_btn_h.content_margin_left = 10.0
	_s_slot_btn_h.content_margin_right = 10.0
	_s_slot_btn_h.content_margin_top = 4.0
	_s_slot_btn_h.content_margin_bottom = 4.0

	_s_limpar_n = StyleBoxFlat.new()
	_s_limpar_n.bg_color = Color(0.75, 0.15, 0.15, 1)
	_s_limpar_n.corner_radius_top_right = 6
	_s_limpar_n.corner_radius_bottom_right = 6

	_s_limpar_h = StyleBoxFlat.new()
	_s_limpar_h.bg_color = Color(0.6, 0.1, 0.1, 1)
	_s_limpar_h.corner_radius_top_right = 6
	_s_limpar_h.corner_radius_bottom_right = 6

	_s_delete_n = StyleBoxFlat.new()
	_s_delete_n.bg_color = Color(0.75, 0.15, 0.15, 1)
	_s_delete_n.corner_radius_top_left = 6
	_s_delete_n.corner_radius_top_right = 6
	_s_delete_n.corner_radius_bottom_right = 6
	_s_delete_n.corner_radius_bottom_left = 6
	_s_delete_n.content_margin_left = 8.0
	_s_delete_n.content_margin_right = 8.0
	_s_delete_n.content_margin_top = 6.0
	_s_delete_n.content_margin_bottom = 6.0

	_s_delete_h = StyleBoxFlat.new()
	_s_delete_h.bg_color = Color(0.6, 0.1, 0.1, 1)
	_s_delete_h.corner_radius_top_left = 6
	_s_delete_h.corner_radius_top_right = 6
	_s_delete_h.corner_radius_bottom_right = 6
	_s_delete_h.corner_radius_bottom_left = 6
	_s_delete_h.content_margin_left = 8.0
	_s_delete_h.content_margin_right = 8.0
	_s_delete_h.content_margin_top = 6.0
	_s_delete_h.content_margin_bottom = 6.0

	_s_field_error = StyleBoxFlat.new()
	_s_field_error.bg_color = Color(0.28, 0.12, 0.46, 0.9)
	_s_field_error.border_width_left = 2
	_s_field_error.border_width_top = 2
	_s_field_error.border_width_right = 2
	_s_field_error.border_width_bottom = 2
	_s_field_error.border_color = Color(0.85, 0.15, 0.15, 1)
	_s_field_error.corner_radius_top_left = 6
	_s_field_error.corner_radius_top_right = 6
	_s_field_error.corner_radius_bottom_right = 6
	_s_field_error.corner_radius_bottom_left = 6
	_s_field_error.content_margin_left = 10.0
	_s_field_error.content_margin_right = 10.0
	_s_field_error.content_margin_top = 6.0
	_s_field_error.content_margin_bottom = 6.0

func setup(pergunta: Pergunta) -> void:
	_pergunta = pergunta

func set_numero(n: int) -> void:
	%NumeroLabel.text = "Pergunta " + str(n)

func _ready() -> void:
	if _pergunta == null:
		_pergunta = Pergunta.new()
	_ensure_styles()
	_apply_card_style()
	_apply_button_styles()
	%EnunciadoEdit.text = _pergunta.enunciadoTexto
	_update_media_labels()
	_enunciado_error = _make_inline_error("enunciado não pode estar vazio")
	$CardVBox.add_child(_enunciado_error)
	$CardVBox.move_child(_enunciado_error, %EnunciadoEdit.get_index() + 1)
	_alternativas_error = _make_inline_error("")
	$CardVBox.add_child(_alternativas_error)
	$CardVBox.move_child(_alternativas_error, %AlternativasContainer.get_index() + 1)
	%EnunciadoEdit.focus_exited.connect(_on_enunciado_focus_exited)
	for i in _pergunta.alternativasTexto.size():
		var correta := false
		if i < _pergunta.alternativasCorretas.size():
			correta = _pergunta.alternativasCorretas[i]
		var audio: AudioStream = null
		if i < _pergunta.alternativasAudios.size():
			audio = _pergunta.alternativasAudios[i]
		_add_alternativa_row(_pergunta.alternativasTexto[i], correta, audio)

func _apply_card_style() -> void:
	add_theme_stylebox_override("panel", _s_card)
	%NumeroLabel.add_theme_color_override("font_color", Color(0.97, 0.78, 0.12, 1))
	$CardVBox/AlternativasLabel.add_theme_color_override("font_color", Color.WHITE)
	%EnunciadoEdit.add_theme_stylebox_override("normal", _s_field)
	%EnunciadoEdit.add_theme_color_override("font_color", Color.WHITE)
	%EnunciadoEdit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))

func _apply_button_styles() -> void:
	for btn in [%BotaoImagem, $CardVBox/BotaoAdicionarAlternativa]:
		btn.add_theme_stylebox_override("normal", _s_yellow)
		btn.add_theme_color_override("font_color", Color(0.22, 0.08, 0.35, 1))
	%AudioSlot.add_theme_stylebox_override("panel", _s_slot_empty)
	for btn in [%BotaoReproduzirAudio, %BotaoAudio]:
		btn.add_theme_stylebox_override("normal", _s_slot_btn_n)
		btn.add_theme_stylebox_override("hover", _s_slot_btn_h)
		btn.add_theme_stylebox_override("pressed", _s_slot_btn_h)
		btn.add_theme_color_override("font_color", Color.WHITE)
	%BotaoLimparAudio.add_theme_stylebox_override("normal", _s_limpar_n)
	%BotaoLimparAudio.add_theme_stylebox_override("hover", _s_limpar_h)
	%BotaoLimparAudio.add_theme_stylebox_override("pressed", _s_limpar_h)
	%BotaoLimparAudio.add_theme_color_override("font_color", Color.WHITE)
	$CardVBox/CardHeader/BotaoDeletar.add_theme_stylebox_override("normal", _s_delete_n)
	$CardVBox/CardHeader/BotaoDeletar.add_theme_stylebox_override("hover", _s_delete_h)
	$CardVBox/CardHeader/BotaoDeletar.add_theme_color_override("font_color", Color.WHITE)

func _apply_empty_slot(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", _s_slot_empty)

func _apply_filled_slot(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", _s_slot_filled)

func _update_media_labels() -> void:
	if _pergunta.enunciadoAudio != null:
		_apply_filled_slot(%AudioSlot)
		%BotaoReproduzirAudio.visible = true
		%BotaoLimparAudio.visible = true
	if _pergunta.enunciadoImagem != null:
		%BotaoImagem.text = "Imagem"

func _add_alternativa_row(texto: String = "", correta: bool = false, audio: AudioStream = null) -> void:
	var row := AlternativaRowScene.instantiate()
	row.delete_requested.connect(func():
		row.queue_free()
		call_deferred("_check_correct_state")
	)
	row.audio_requested.connect(_on_row_audio_requested)
	%AlternativasContainer.add_child(row)
	row.setup(texto, correta, audio)
	row.correta_changed.connect(_check_correct_state)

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

func _make_inline_error(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1))
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.visible = false
	return lbl

func _on_enunciado_focus_exited() -> void:
	if %EnunciadoEdit.text.strip_edges().is_empty():
		%EnunciadoEdit.add_theme_stylebox_override("normal", _s_field_error)
		_enunciado_error.visible = true
	else:
		%EnunciadoEdit.add_theme_stylebox_override("normal", _s_field)
		_enunciado_error.visible = false

func _check_correct_state() -> void:
	var rows := %AlternativasContainer.get_children().filter(
		func(r): return is_instance_valid(r) and not r.is_queued_for_deletion()
	)
	if rows.is_empty():
		_alternativas_error.text = "adicione pelo menos uma alternativa"
		_alternativas_error.visible = true
		return
	var has_correct := rows.any(func(r): return r.collect_data().correta)
	if not has_correct:
		_alternativas_error.text = "marque pelo menos uma alternativa como correta"
		_alternativas_error.visible = true
	else:
		_alternativas_error.visible = false

func validate(numero: int) -> Array[String]:
	var errors: Array[String] = []
	var prefix := "Pergunta %d" % numero
	if %EnunciadoEdit.text.strip_edges().is_empty():
		errors.append("%s: enunciado está vazio" % prefix)
		%EnunciadoEdit.add_theme_stylebox_override("normal", _s_field_error)
		_enunciado_error.visible = true
	else:
		%EnunciadoEdit.add_theme_stylebox_override("normal", _s_field)
		_enunciado_error.visible = false
	var rows := %AlternativasContainer.get_children()
	if rows.is_empty():
		errors.append("%s: nenhuma alternativa adicionada" % prefix)
		_alternativas_error.text = "adicione pelo menos uma alternativa"
		_alternativas_error.visible = true
	else:
		var has_correct := false
		for i in rows.size():
			for e in rows[i].validate():
				errors.append("%s, alternativa %d: %s" % [prefix, i + 1, e])
			if rows[i].collect_data().correta:
				has_correct = true
		if not has_correct:
			errors.append("%s: nenhuma alternativa correta marcada" % prefix)
			_alternativas_error.text = "marque pelo menos uma alternativa como correta"
			_alternativas_error.visible = true
		else:
			_alternativas_error.visible = false
	return errors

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
