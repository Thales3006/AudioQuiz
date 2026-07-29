extends HBoxContainer

signal delete_requested
signal audio_requested(callback: Callable)
signal correta_changed

var _audio: AudioStream = null

static var _icon_unchecked: ImageTexture = null
static var _icon_checked: ImageTexture = null
static var _s_slot_empty: StyleBoxFlat = null
static var _s_slot_filled: StyleBoxFlat = null
static var _s_slot_btn_n: StyleBoxFlat = null
static var _s_slot_btn_h: StyleBoxFlat = null
static var _s_limpar_n: StyleBoxFlat = null
static var _s_limpar_h: StyleBoxFlat = null
static var _s_delete_n: StyleBoxFlat = null
static var _s_delete_h: StyleBoxFlat = null
static var _s_field: StyleBoxFlat = null
static var _s_field_error: StyleBoxFlat = null

static func _ensure_styles() -> void:
	if _s_slot_empty != null:
		return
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
	_s_delete_n.content_margin_top = 4.0
	_s_delete_n.content_margin_bottom = 4.0

	_s_delete_h = StyleBoxFlat.new()
	_s_delete_h.bg_color = Color(0.6, 0.1, 0.1, 1)
	_s_delete_h.corner_radius_top_left = 6
	_s_delete_h.corner_radius_top_right = 6
	_s_delete_h.corner_radius_bottom_right = 6
	_s_delete_h.corner_radius_bottom_left = 6
	_s_delete_h.content_margin_left = 8.0
	_s_delete_h.content_margin_right = 8.0
	_s_delete_h.content_margin_top = 4.0
	_s_delete_h.content_margin_bottom = 4.0

	_s_field = StyleBoxFlat.new()
	_s_field.bg_color = Color(0.28, 0.12, 0.46, 0.9)
	_s_field.corner_radius_top_left = 6
	_s_field.corner_radius_top_right = 6
	_s_field.corner_radius_bottom_right = 6
	_s_field.corner_radius_bottom_left = 6
	_s_field.content_margin_left = 8.0
	_s_field.content_margin_right = 8.0
	_s_field.content_margin_top = 4.0
	_s_field.content_margin_bottom = 4.0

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
	_s_field_error.content_margin_left = 8.0
	_s_field_error.content_margin_right = 8.0
	_s_field_error.content_margin_top = 4.0
	_s_field_error.content_margin_bottom = 4.0

	if _icon_unchecked == null:
		_icon_unchecked = _make_check_icon(false)
		_icon_checked = _make_check_icon(true)

func _ready() -> void:
	_ensure_styles()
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
	$BotaoDeletar.add_theme_stylebox_override("normal", _s_delete_n)
	$BotaoDeletar.add_theme_stylebox_override("hover", _s_delete_h)
	$BotaoDeletar.add_theme_color_override("font_color", Color.WHITE)
	%TextoEdit.add_theme_stylebox_override("normal", _s_field)
	%TextoEdit.add_theme_color_override("font_color", Color.WHITE)
	%TextoEdit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))
	%CorretaCheck.add_theme_icon_override("unchecked", _icon_unchecked)
	%CorretaCheck.add_theme_icon_override("checked", _icon_checked)
	%CorretaCheck.add_theme_color_override("font_color", Color.WHITE)
	var err_lbl := Label.new()
	err_lbl.name = "TextoErrorLabel"
	err_lbl.text = "campo obrigatório"
	err_lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1))
	err_lbl.add_theme_font_size_override("font_size", 11)
	err_lbl.visible = false
	add_child(err_lbl)
	move_child(err_lbl, %TextoEdit.get_index() + 1)
	%TextoEdit.focus_exited.connect(_on_texto_focus_exited)
	%CorretaCheck.toggled.connect(_on_check_toggled)

static func _make_check_icon(checked: bool) -> ImageTexture:
	const SIZE := 16
	const BORDER := 2
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var bg := Color(0.1, 0.05, 0.2, 1.0) if not checked else Color(0.08, 0.28, 0.12, 1.0)
	var border_col := Color(0.78, 0.65, 1.0, 1.0) if not checked else Color(0.3, 0.88, 0.42, 1.0)
	img.fill(bg)
	for x in SIZE:
		for y in SIZE:
			if x < BORDER or x >= SIZE - BORDER or y < BORDER or y >= SIZE - BORDER:
				img.set_pixel(x, y, border_col)
	if checked:
		for px in [
			Vector2i(3, 9), Vector2i(3, 10),
			Vector2i(4, 10), Vector2i(4, 11),
			Vector2i(5, 11), Vector2i(5, 12),
			Vector2i(6, 10), Vector2i(6, 11),
			Vector2i(7, 9), Vector2i(7, 10),
			Vector2i(8, 8), Vector2i(8, 9),
			Vector2i(9, 7), Vector2i(9, 8),
			Vector2i(10, 6), Vector2i(10, 7),
			Vector2i(11, 5), Vector2i(11, 6),
			Vector2i(12, 4), Vector2i(12, 5),
		]:
			img.set_pixel(px.x, px.y, Color.WHITE)
	return ImageTexture.create_from_image(img)

func _apply_empty_slot(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", _s_slot_empty)

func _apply_filled_slot(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", _s_slot_filled)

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

func _on_texto_focus_exited() -> void:
	var lbl := get_node("TextoErrorLabel") as Label
	if %TextoEdit.text.strip_edges().is_empty():
		%TextoEdit.add_theme_stylebox_override("normal", _s_field_error)
		lbl.visible = true
	else:
		%TextoEdit.add_theme_stylebox_override("normal", _s_field)
		lbl.visible = false

func _on_check_toggled(_pressed: bool) -> void:
	correta_changed.emit()

func validate() -> Array[String]:
	var errors: Array[String] = []
	var lbl := get_node("TextoErrorLabel") as Label
	if %TextoEdit.text.strip_edges().is_empty():
		errors.append("texto vazio")
		%TextoEdit.add_theme_stylebox_override("normal", _s_field_error)
		lbl.visible = true
	else:
		%TextoEdit.add_theme_stylebox_override("normal", _s_field)
		lbl.visible = false
	return errors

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
