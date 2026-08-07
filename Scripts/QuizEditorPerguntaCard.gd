extends PanelContainer

signal delete_requested
signal media_requested(callback: Callable)

const AlternativaRowScene = preload("res://Scenes/QuizEditorAlternativaRow.tscn")

var _pergunta: Pergunta = null
var _enunciado_error: Label = null
var _alternativas_error: Label = null
var _descricao_edit: TextEdit = null
var _descricao_popup: PopupPanel = null
var _descricao_preview_label: Label = null
var _descricao_audio_slot: PanelContainer = null
var _descricao_play_btn: Button = null
var _descricao_clear_btn: Button = null
var _descricao_modo_texto_btn: Button = null
var _descricao_modo_audio_btn: Button = null
var _descricao_error: Label = null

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
	_enunciado_error = _make_inline_error("enunciado não pode estar vazio")
	$CardVBox.add_child(_enunciado_error)
	$CardVBox.move_child(_enunciado_error, %EnunciadoEdit.get_index() + 1)
	_alternativas_error = _make_inline_error("")
	$CardVBox.add_child(_alternativas_error)
	$CardVBox.move_child(_alternativas_error, %AlternativasContainer.get_index() + 1)
	%EnunciadoEdit.focus_exited.connect(_on_enunciado_focus_exited)
	_build_descricao_section()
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
	add_theme_stylebox_override("panel", _s_card)
	%NumeroLabel.add_theme_color_override("font_color", Color(0.97, 0.78, 0.12, 1))
	$CardVBox/AlternativasLabel.add_theme_color_override("font_color", Color.WHITE)
	%EnunciadoEdit.add_theme_stylebox_override("normal", _s_field)
	%EnunciadoEdit.add_theme_color_override("font_color", Color.WHITE)
	%EnunciadoEdit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))
	var inner := StyleBoxFlat.new()
	inner.bg_color = Color(0.22, 0.10, 0.36, 0.70)
	inner.border_width_left = 2
	inner.border_width_top = 2
	inner.border_width_right = 2
	inner.border_width_bottom = 2
	inner.border_color = Color(0.55, 0.45, 0.75, 0.80)
	inner.corner_radius_top_left = 8
	inner.corner_radius_top_right = 8
	inner.corner_radius_bottom_right = 8
	inner.corner_radius_bottom_left = 8
	inner.content_margin_left = 12.0
	inner.content_margin_right = 12.0
	inner.content_margin_top = 10.0
	inner.content_margin_bottom = 10.0
	$CardVBox/ContentHBox/ImageCard.add_theme_stylebox_override("panel", inner)
	%PreviewPlaceholder.add_theme_color_override("font_color", Color(0.55, 0.45, 0.75, 0.85))

func _apply_button_styles() -> void:
	for btn in [%BotaoImagem, $CardVBox/BotaoAdicionarAlternativa]:
		btn.add_theme_stylebox_override("normal", _s_yellow)
		var h := _s_yellow.duplicate() as StyleBoxFlat
		h.bg_color = Color(0.95, 0.68, 0.05, 1)
		btn.add_theme_stylebox_override("hover", h)
		btn.add_theme_stylebox_override("pressed", h)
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
		%PreviewImage.texture = _pergunta.enunciadoImagem
		%PreviewImage.visible = true
		%PreviewPlaceholder.visible = false
		%BotaoImagem.text = "Alterar imagem"
	if _descricao_edit != null:
		if _pergunta.imagemDescricaoAudio != null:
			_apply_descricao_ui("audio")
			_apply_filled_slot(_descricao_audio_slot)
			_descricao_play_btn.visible = true
			_descricao_clear_btn.visible = true
		else:
			_apply_descricao_ui("texto")
			_descricao_edit.text = _pergunta.imagemDescricaoTexto
			_update_descricao_preview()
		_check_descricao_state()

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

func _check_descricao_state() -> void:
	if _descricao_error == null:
		return
	if _pergunta.enunciadoImagem == null:
		_descricao_error.visible = false
		return
	var text_filled := not _pergunta.imagemDescricaoTexto.strip_edges().is_empty()
	var audio_filled := _pergunta.imagemDescricaoAudio != null
	_descricao_error.visible = not (text_filled or audio_filled)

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
	if _pergunta.enunciadoImagem != null:
		var text_filled := not _pergunta.imagemDescricaoTexto.strip_edges().is_empty()
		var audio_filled := _pergunta.imagemDescricaoAudio != null
		if not (text_filled or audio_filled):
			errors.append("%s: imagem sem descrição (adicione texto ou áudio de descrição)" % prefix)
			if _descricao_error:
				_descricao_error.visible = true
		else:
			if _descricao_error:
				_descricao_error.visible = false
	else:
		if _descricao_error:
			_descricao_error.visible = false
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
		%PreviewImage.texture = resource as Texture2D
		%PreviewImage.visible = true
		%PreviewPlaceholder.visible = false
		%BotaoImagem.text = "Alterar imagem"
		_check_descricao_state()
	)

func _build_descricao_section() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)

	var lbl := Label.new()
	lbl.text = "Descrição:"
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl)

	var toggle_hbox := HBoxContainer.new()
	toggle_hbox.add_theme_constant_override("separation", 4)
	_descricao_modo_texto_btn = _make_toggle_btn("Texto")
	_descricao_modo_audio_btn = _make_toggle_btn("Áudio")
	_descricao_modo_texto_btn.pressed.connect(func():
		_set_descricao_mode("texto")
		_open_descricao_popup()
	)
	_descricao_modo_audio_btn.pressed.connect(func(): _set_descricao_mode("audio"))
	toggle_hbox.add_child(_descricao_modo_texto_btn)
	toggle_hbox.add_child(_descricao_modo_audio_btn)
	vbox.add_child(toggle_hbox)

	_descricao_preview_label = Label.new()
	_descricao_preview_label.text = "Nenhum texto adicionado"
	_descricao_preview_label.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 0.7))
	_descricao_preview_label.add_theme_font_size_override("font_size", 11)
	_descricao_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao_preview_label.custom_minimum_size = Vector2(0, 28)
	vbox.add_child(_descricao_preview_label)

	_descricao_audio_slot = PanelContainer.new()
	_descricao_audio_slot.add_theme_stylebox_override("panel", _s_slot_empty)
	_descricao_audio_slot.visible = false
	var slot_hbox := HBoxContainer.new()
	slot_hbox.add_theme_constant_override("separation", 0)
	_descricao_play_btn = Button.new()
	_descricao_play_btn.text = "▶"
	_descricao_play_btn.custom_minimum_size = Vector2(36, 0)
	_descricao_play_btn.visible = false
	_descricao_play_btn.add_theme_stylebox_override("normal", _s_slot_btn_n)
	_descricao_play_btn.add_theme_stylebox_override("hover", _s_slot_btn_h)
	_descricao_play_btn.add_theme_stylebox_override("pressed", _s_slot_btn_h)
	_descricao_play_btn.add_theme_color_override("font_color", Color.WHITE)
	_descricao_play_btn.pressed.connect(_on_descricao_play_pressed)
	slot_hbox.add_child(_descricao_play_btn)
	var audio_btn := Button.new()
	audio_btn.text = "Áudio"
	audio_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_btn.add_theme_stylebox_override("normal", _s_slot_btn_n)
	audio_btn.add_theme_stylebox_override("hover", _s_slot_btn_h)
	audio_btn.add_theme_stylebox_override("pressed", _s_slot_btn_h)
	audio_btn.add_theme_color_override("font_color", Color.WHITE)
	audio_btn.pressed.connect(_on_descricao_audio_pressed)
	slot_hbox.add_child(audio_btn)
	_descricao_clear_btn = Button.new()
	_descricao_clear_btn.text = "✕"
	_descricao_clear_btn.custom_minimum_size = Vector2(36, 0)
	_descricao_clear_btn.visible = false
	_descricao_clear_btn.add_theme_stylebox_override("normal", _s_limpar_n)
	_descricao_clear_btn.add_theme_stylebox_override("hover", _s_limpar_h)
	_descricao_clear_btn.add_theme_stylebox_override("pressed", _s_limpar_h)
	_descricao_clear_btn.add_theme_color_override("font_color", Color.WHITE)
	_descricao_clear_btn.pressed.connect(_on_descricao_clear_pressed)
	slot_hbox.add_child(_descricao_clear_btn)
	_descricao_audio_slot.add_child(slot_hbox)
	vbox.add_child(_descricao_audio_slot)

	_descricao_error = _make_inline_error("imagem requer uma descrição (adicione texto ou áudio)")
	vbox.add_child(_descricao_error)
	$CardVBox/ContentHBox/ImageCard/ImageCardVBox.add_child(vbox)
	_apply_descricao_ui("texto")
	_build_descricao_popup()

func _make_toggle_btn(label: String) -> Button:
	var btn := Button.new()
	btn.text = label
	return btn

func _apply_descricao_ui(mode: String) -> void:
	var texto_active := mode == "texto"
	if _descricao_preview_label != null:
		_descricao_preview_label.visible = texto_active
	_descricao_audio_slot.visible = not texto_active
	var active_btn := _descricao_modo_texto_btn if texto_active else _descricao_modo_audio_btn
	var inactive_btn := _descricao_modo_audio_btn if texto_active else _descricao_modo_texto_btn
	_apply_toggle_active(active_btn)
	_apply_toggle_inactive(inactive_btn)

func _make_toggle_stylebox(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = 5
	s.corner_radius_top_right = 5
	s.corner_radius_bottom_right = 5
	s.corner_radius_bottom_left = 5
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 4.0
	s.content_margin_bottom = 4.0
	return s

func _apply_toggle_active(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", _make_toggle_stylebox(Color(0.97, 0.78, 0.12, 1)))
	btn.add_theme_stylebox_override("hover", _make_toggle_stylebox(Color(0.82, 0.62, 0.04, 1)))
	btn.add_theme_stylebox_override("pressed", _make_toggle_stylebox(Color(0.70, 0.52, 0.03, 1)))
	btn.add_theme_color_override("font_color", Color(0.18, 0.06, 0.30, 1))

func _apply_toggle_inactive(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", _make_toggle_stylebox(Color(0.30, 0.14, 0.50, 0.9)))
	btn.add_theme_stylebox_override("hover", _make_toggle_stylebox(Color(0.97, 0.78, 0.12, 0.25)))
	btn.add_theme_stylebox_override("pressed", _make_toggle_stylebox(Color(0.97, 0.78, 0.12, 0.40)))
	btn.add_theme_color_override("font_color", Color(0.75, 0.65, 0.95, 1))

func _set_descricao_mode(mode: String) -> void:
	_apply_descricao_ui(mode)
	if mode == "texto":
		_pergunta.imagemDescricaoAudio = null
		_apply_empty_slot(_descricao_audio_slot)
		_descricao_play_btn.visible = false
		_descricao_clear_btn.visible = false
	else:
		_pergunta.imagemDescricaoTexto = ""
		if _descricao_edit != null:
			_descricao_edit.text = ""
		_update_descricao_preview()
	_check_descricao_state()

func _on_descricao_audio_pressed() -> void:
	media_requested.emit(func(resource: Resource):
		_pergunta.imagemDescricaoAudio = resource as AudioStream
		_apply_filled_slot(_descricao_audio_slot)
		_descricao_play_btn.visible = true
		_descricao_clear_btn.visible = true
		_check_descricao_state()
	)

func _on_descricao_play_pressed() -> void:
	if _pergunta.imagemDescricaoAudio:
		$AudioPlayer.stream = _pergunta.imagemDescricaoAudio
		$AudioPlayer.play()

func _on_descricao_clear_pressed() -> void:
	_pergunta.imagemDescricaoAudio = null
	_apply_empty_slot(_descricao_audio_slot)
	_descricao_play_btn.visible = false
	_descricao_clear_btn.visible = false
	_check_descricao_state()

func _build_descricao_popup() -> void:
	_descricao_popup = PopupPanel.new()
	_descricao_popup.min_size = Vector2(440, 300)

	var popup_style := StyleBoxFlat.new()
	popup_style.bg_color = Color(0.15, 0.05, 0.28, 0.97)
	popup_style.border_width_left = 2
	popup_style.border_width_top = 2
	popup_style.border_width_right = 2
	popup_style.border_width_bottom = 2
	popup_style.border_color = Color(0.97, 0.75, 0.1, 1)
	popup_style.corner_radius_top_left = 10
	popup_style.corner_radius_top_right = 10
	popup_style.corner_radius_bottom_right = 10
	popup_style.corner_radius_bottom_left = 10
	_descricao_popup.add_theme_stylebox_override("panel", popup_style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)

	var title := Label.new()
	title.text = "Descrição da imagem (texto)"
	title.add_theme_color_override("font_color", Color(0.97, 0.78, 0.12, 1))
	title.add_theme_font_size_override("font_size", 14)
	vbox.add_child(title)

	_descricao_edit = TextEdit.new()
	_descricao_edit.placeholder_text = "Digite a descrição da imagem..."
	_descricao_edit.custom_minimum_size = Vector2(0, 160)
	_descricao_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_descricao_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_descricao_edit.add_theme_stylebox_override("normal", _s_field)
	_descricao_edit.add_theme_stylebox_override("focus", _s_field)
	_descricao_edit.add_theme_color_override("font_color", Color.WHITE)
	_descricao_edit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))
	vbox.add_child(_descricao_edit)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.add_theme_constant_override("separation", 8)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_hbox.add_child(spacer)

	var cancel_btn := Button.new()
	cancel_btn.text = "Cancelar"
	cancel_btn.add_theme_stylebox_override("normal", _make_toggle_stylebox(Color(0.30, 0.14, 0.50, 0.9)))
	cancel_btn.add_theme_stylebox_override("hover", _make_toggle_stylebox(Color(0.40, 0.20, 0.62, 0.9)))
	cancel_btn.add_theme_color_override("font_color", Color(0.85, 0.75, 1.0, 1))
	cancel_btn.pressed.connect(_on_descricao_popup_cancel)
	btn_hbox.add_child(cancel_btn)

	var confirm_btn := Button.new()
	confirm_btn.text = "Confirmar"
	confirm_btn.add_theme_stylebox_override("normal", _make_toggle_stylebox(Color(0.97, 0.78, 0.12, 1)))
	confirm_btn.add_theme_stylebox_override("hover", _make_toggle_stylebox(Color(0.82, 0.62, 0.04, 1)))
	confirm_btn.add_theme_color_override("font_color", Color(0.18, 0.06, 0.30, 1))
	confirm_btn.pressed.connect(_on_descricao_popup_confirm)
	btn_hbox.add_child(confirm_btn)

	vbox.add_child(btn_hbox)
	margin.add_child(vbox)
	_descricao_popup.add_child(margin)
	get_tree().root.add_child(_descricao_popup)
	tree_exiting.connect(func():
		if is_instance_valid(_descricao_popup):
			_descricao_popup.queue_free()
	)

func _open_descricao_popup() -> void:
	_descricao_edit.text = _pergunta.imagemDescricaoTexto
	_descricao_popup.popup_centered()

func _on_descricao_popup_cancel() -> void:
	_descricao_popup.hide()

func _on_descricao_popup_confirm() -> void:
	_pergunta.imagemDescricaoTexto = _descricao_edit.text.strip_edges()
	_update_descricao_preview()
	_check_descricao_state()
	_descricao_popup.hide()

func _update_descricao_preview() -> void:
	if _descricao_preview_label == null:
		return
	var text := _pergunta.imagemDescricaoTexto
	if text.strip_edges().is_empty():
		_descricao_preview_label.text = "Nenhum texto adicionado"
		_descricao_preview_label.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 0.7))
	else:
		var preview := text if text.length() <= 50 else text.substr(0, 50) + "..."
		_descricao_preview_label.text = preview
		_descricao_preview_label.add_theme_color_override("font_color", Color.WHITE)
