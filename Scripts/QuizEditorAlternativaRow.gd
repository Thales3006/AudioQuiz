extends HBoxContainer

signal delete_requested
signal audio_requested(callback: Callable)

var _audio: AudioStream = null

func _ready() -> void:
	# Audio slot: PanelContainer holds the group background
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
	red.content_margin_top = 4.0
	red.content_margin_bottom = 4.0
	$BotaoDeletar.add_theme_stylebox_override("normal", red)
	var rh := red.duplicate() as StyleBoxFlat
	rh.bg_color = Color(0.6, 0.1, 0.1, 1)
	$BotaoDeletar.add_theme_stylebox_override("hover", rh)
	$BotaoDeletar.add_theme_color_override("font_color", Color.WHITE)
	# Text field: lighter purple, white text
	var field := StyleBoxFlat.new()
	field.bg_color = Color(0.28, 0.12, 0.46, 0.9)
	field.corner_radius_top_left = 6
	field.corner_radius_top_right = 6
	field.corner_radius_bottom_right = 6
	field.corner_radius_bottom_left = 6
	field.content_margin_left = 8.0
	field.content_margin_right = 8.0
	field.content_margin_top = 4.0
	field.content_margin_bottom = 4.0
	%TextoEdit.add_theme_stylebox_override("normal", field)
	%TextoEdit.add_theme_color_override("font_color", Color.WHITE)
	%TextoEdit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))
	%CorretaCheck.add_theme_color_override("font_color", Color.WHITE)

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

func setup(texto: String, correta: bool, audio: AudioStream) -> void:
	_audio = audio
	call_deferred("_apply_setup", texto, correta)

func _apply_setup(texto: String, correta: bool) -> void:
	%TextoEdit.text = texto
	%CorretaCheck.button_pressed = correta
	if _audio != null:
		_apply_filled_slot(%AudioSlot)
		%BotaoReproduzirAudio.visible = true
		%BotaoLimparAudio.visible = true

func collect_data() -> Dictionary:
	return {
		"texto": %TextoEdit.text.strip_edges(),
		"correta": %CorretaCheck.button_pressed,
		"audio": _audio
	}

func _on_botao_audio_pressed() -> void:
	audio_requested.emit(func(resource: Resource):
		_audio = resource as AudioStream
		_apply_filled_slot(%AudioSlot)
		%BotaoReproduzirAudio.visible = true
		%BotaoLimparAudio.visible = true
	)

func _on_botao_reproduzir_audio_pressed() -> void:
	if _audio:
		$AudioPlayer.stream = _audio
		$AudioPlayer.play()

func _on_botao_limpar_audio_pressed() -> void:
	_audio = null
	_apply_empty_slot(%AudioSlot)
	%BotaoReproduzirAudio.visible = false
	%BotaoLimparAudio.visible = false

func _on_botao_deletar_pressed() -> void:
	delete_requested.emit()
