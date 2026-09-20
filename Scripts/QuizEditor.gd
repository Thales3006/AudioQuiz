extends Control

const PerguntaCardScene = preload("res://Scenes/QuizEditorPerguntaCard.tscn")

var _quiz: Quiz = null
var _quiz_path: String = ""
var _pending_callback: Callable

enum DialogTarget { TITULO_AUDIO, CAPA_IMAGEM, SOM_CORRETO, SOM_ERRADO, CALLBACK }
var _dialog_target: DialogTarget = DialogTarget.TITULO_AUDIO
var _field_normal_style: StyleBoxFlat = null
var _field_error_style: StyleBoxFlat = null
var _notification: Control = null
var _titulo_error: Label = null
var _tags_error: Label = null

func setup(quiz: Quiz, path: String) -> void:
	_quiz = quiz
	_quiz_path = path

func _ready() -> void:
	get_tree().get_root().get_child(0).get_node("ControladorAudio").stop()
	if _quiz == null:
		_quiz = Quiz.new()
	_apply_styles()
	_populate_quiz_info()
	get_tree().get_root().get_child(0).get_node("ControladorAudio").show_loading()
	call_deferred("_populate_perguntas")
	_titulo_error = Label.new()
	_titulo_error.text = "título não pode estar vazio"
	_titulo_error.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1))
	_titulo_error.add_theme_font_size_override("font_size", 11)
	_titulo_error.visible = false
	var titulo_parent := %TituloEdit.get_parent()
	titulo_parent.add_child(_titulo_error)
	titulo_parent.move_child(_titulo_error, %TituloEdit.get_index() + 1)
	%TituloEdit.focus_exited.connect(_on_titulo_focus_exited)
	_tags_error = Label.new()
	_tags_error.text = "adicione pelo menos uma tag"
	_tags_error.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1))
	_tags_error.add_theme_font_size_override("font_size", 11)
	_tags_error.visible = false
	var tags_parent := %TagsEdit.get_parent()
	tags_parent.add_child(_tags_error)
	tags_parent.move_child(_tags_error, %TagsEdit.get_index() + 1)
	%TagsEdit.focus_exited.connect(_on_tags_focus_exited)
	%TopBar.get_node("TopBarHBox/BotaoVoltar").call_deferred("grab_focus")

func _apply_styles() -> void:
	# TopBar: transparent so the purple background shows through
	%TopBar.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	# Save button: game yellow
	var save_btn := %TopBar.get_node("TopBarHBox/BotaoSalvar") as Button
	_apply_yellow_btn(save_btn)

	# Info card and image preview panel: dark purple with yellow border
	%QuizInfoCard.add_theme_stylebox_override("panel", _make_card_stylebox())
	%ImagePreviewPanel.add_theme_stylebox_override("panel", _make_card_stylebox())

	# Field labels inside the info card: white text
	var info_vbox := %QuizInfoCard.get_node("QuizInfoVBox") as VBoxContainer
	for child in info_vbox.get_children():
		if child is Label:
			child.add_theme_color_override("font_color", Color.WHITE)

	# Input fields: lighter purple background, white text
	_field_normal_style = _apply_field_style(%TituloEdit)
	_apply_field_style(%TagsEdit)
	_field_error_style = _field_normal_style.duplicate() as StyleBoxFlat
	_field_error_style.border_width_left = 2
	_field_error_style.border_width_top = 2
	_field_error_style.border_width_right = 2
	_field_error_style.border_width_bottom = 2
	_field_error_style.border_color = Color(0.85, 0.15, 0.15, 1)

	# Audio slots: PanelContainers hold the group background color
	for slot in [%TituloAudioSlot, %SomCorretoSlot, %SomErradoSlot]:
		_apply_empty_slot(slot)
	# Inner slot buttons: transparent so the slot color shows through
	for btn in [
		%BotaoReproduzirTituloAudio, %BotaoTituloAudio,
		%BotaoReproduzirSomCorreto, %BotaoSomCorreto,
		%BotaoReproduzirSomErrado, %BotaoSomErrado
	]:
		_apply_slot_btn(btn)
	# Clear buttons: red background inside the slot
	for btn in [%BotaoLimparTituloAudio, %BotaoLimparSomCorreto, %BotaoLimparSomErrado]:
		_apply_slot_limpar_btn(btn)
	# Cover image button: standalone, not in a slot
	_apply_empty_media_btn(%BotaoCapaImagem)

	# Add pergunta button: yellow action color
	_apply_yellow_btn(%BotaoAdicionarPergunta)

	# Placeholder text styling
	%PreviewPlaceholder.add_theme_color_override("font_color", Color(0.55, 0.45, 0.75, 0.85))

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

func _apply_field_style(edit: LineEdit) -> StyleBoxFlat:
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
	edit.add_theme_stylebox_override("normal", s)
	edit.add_theme_stylebox_override("focus", s)
	edit.add_theme_color_override("font_color", Color.WHITE)
	edit.add_theme_color_override("font_placeholder_color", Color(0.75, 0.75, 0.75, 0.7))
	return s

func _apply_yellow_btn(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", _make_yellow_stylebox())
	var h := _make_yellow_stylebox()
	h.bg_color = Color(0.95, 0.68, 0.05, 1)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color(0.18, 0.06, 0.30, 1))

func _make_yellow_stylebox() -> StyleBoxFlat:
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
	return s

func _apply_empty_media_btn(btn: Button) -> void:
	var s := StyleBoxFlat.new()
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
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 8.0
	s.content_margin_bottom = 8.0
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.28, 0.14, 0.48, 0.7)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color(0.78, 0.72, 0.92, 0.95))

func _apply_filled_media_btn(btn: Button) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.15, 0.62, 0.28, 1)
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.corner_radius_bottom_left = 8
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 8.0
	s.content_margin_bottom = 8.0
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.1, 0.5, 0.22, 1)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color.WHITE)

func _populate_quiz_info() -> void:
	%TituloEdit.text = _quiz.tituloTexto
	%TagsEdit.text = ",".join(Array(_quiz.tagsTexto))
	if _quiz.tituloAudio != null:
		_apply_filled_slot(%TituloAudioSlot)
		%BotaoReproduzirTituloAudio.visible = true
		%BotaoLimparTituloAudio.visible = true
	if _quiz.capaImagem != null:
		%PreviewImage.texture = _quiz.capaImagem
		%PreviewImage.visible = true
		%PreviewPlaceholder.visible = false
		%BotaoCapaImagem.text = "Alterar Capa"
		_apply_filled_media_btn(%BotaoCapaImagem)
	if _quiz.somCorreto != null:
		_apply_filled_slot(%SomCorretoSlot)
		%BotaoReproduzirSomCorreto.visible = true
		%BotaoLimparSomCorreto.visible = true
	if _quiz.somErrado != null:
		_apply_filled_slot(%SomErradoSlot)
		%BotaoReproduzirSomErrado.visible = true
		%BotaoLimparSomErrado.visible = true

func _populate_perguntas() -> void:
	for p in _quiz.perguntasArray:
		_add_pergunta_card(p, false)
	_update_pergunta_numbers()
	get_tree().get_root().get_child(0).get_node("ControladorAudio").hide_loading()

func _add_pergunta_card(pergunta: Pergunta = null, update_numbers: bool = true) -> void:
	if pergunta == null:
		pergunta = Pergunta.new()
	var card := PerguntaCardScene.instantiate()
	card.setup(pergunta)
	card.delete_requested.connect(_on_pergunta_delete_requested.bind(card))
	card.media_requested.connect(_on_pergunta_media_requested)
	%PerguntasContainer.add_child(card)
	if update_numbers:
		_update_pergunta_numbers()

func _update_pergunta_numbers() -> void:
	for i in %PerguntasContainer.get_child_count():
		%PerguntasContainer.get_child(i).set_numero(i + 1)

func _on_pergunta_delete_requested(card: Node) -> void:
	card.queue_free()
	await get_tree().process_frame
	_update_pergunta_numbers()

func _on_pergunta_media_requested(callback: Callable) -> void:
	_pending_callback = callback
	_dialog_target = DialogTarget.CALLBACK
	%FileDialog.filters = PackedStringArray([
		"*.mp3,*.wav,*.ogg ; Áudio",
		"*.png,*.jpg,*.jpeg ; Imagem",
		"*.ogv ; Vídeo"
	])
	%FileDialog.popup_centered_ratio(0.85)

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

func _apply_red_btn(btn: Button) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.75, 0.15, 0.15, 1)
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.corner_radius_bottom_left = 8
	s.content_margin_left = 8.0
	s.content_margin_right = 8.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.6, 0.1, 0.1, 1)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color.WHITE)

func _apply_play_btn(btn: Button) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.12, 0.45, 0.72, 1)
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_right = 8
	s.corner_radius_bottom_left = 8
	s.content_margin_left = 6.0
	s.content_margin_right = 6.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.08, 0.35, 0.6, 1)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color.WHITE)

func _on_botao_reproduzir_titulo_audio_pressed() -> void:
	if _quiz.tituloAudio:
		$AudioPlayer.stream = _quiz.tituloAudio
		$AudioPlayer.play()

func _on_botao_reproduzir_som_correto_pressed() -> void:
	if _quiz.somCorreto:
		$AudioPlayer.stream = _quiz.somCorreto
		$AudioPlayer.play()

func _on_botao_reproduzir_som_errado_pressed() -> void:
	if _quiz.somErrado:
		$AudioPlayer.stream = _quiz.somErrado
		$AudioPlayer.play()

func _on_botao_limpar_titulo_audio_pressed() -> void:
	_quiz.tituloAudio = null
	_apply_empty_slot(%TituloAudioSlot)
	%BotaoReproduzirTituloAudio.visible = false
	%BotaoLimparTituloAudio.visible = false

func _on_botao_limpar_som_correto_pressed() -> void:
	_quiz.somCorreto = null
	_apply_empty_slot(%SomCorretoSlot)
	%BotaoReproduzirSomCorreto.visible = false
	%BotaoLimparSomCorreto.visible = false

func _on_botao_limpar_som_errado_pressed() -> void:
	_quiz.somErrado = null
	_apply_empty_slot(%SomErradoSlot)
	%BotaoReproduzirSomErrado.visible = false
	%BotaoLimparSomErrado.visible = false

func _load_resource_from_path(path: String) -> Resource:
	var ext := path.get_extension().to_lower()
	if ext in ["png", "jpg", "jpeg", "webp", "bmp"]:
		var img := Image.load_from_file(path)
		if img:
			return ImageTexture.create_from_image(img)
	elif ext == "mp3":
		var data := FileAccess.get_file_as_bytes(path)
		if data.size() > 0:
			var s := AudioStreamMP3.new()
			s.data = data
			return s
	elif ext == "ogg":
		var data := FileAccess.get_file_as_bytes(path)
		if data.size() > 0:
			return AudioStreamOggVorbis.load_from_buffer(data)
	elif ext == "wav":
		var data := FileAccess.get_file_as_bytes(path)
		if data.size() > 0:
			var tmp := "user://tmp_audio_import.wav"
			var f := FileAccess.open(tmp, FileAccess.WRITE)
			if f:
				f.store_buffer(data)
				f.close()
				return load(tmp)
	elif ext == "ogv":
		var data := FileAccess.get_file_as_bytes(path)
		if data.size() > 0:
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://Resources/Media"))
			var dst := "user://Resources/Media/" + path.get_file()
			var f := FileAccess.open(dst, FileAccess.WRITE)
			if f:
				f.store_buffer(data)
				f.close()
				return load(dst)
	return null

func _on_file_dialog_file_selected(path: String) -> void:
	var res := _load_resource_from_path(path)
	if res == null:
		push_error("Could not load media: " + path)
		return
	match _dialog_target:
		DialogTarget.TITULO_AUDIO:
			_quiz.tituloAudio = res as AudioStream
			_apply_filled_slot(%TituloAudioSlot)
			%BotaoReproduzirTituloAudio.visible = true
			%BotaoLimparTituloAudio.visible = true
		DialogTarget.CAPA_IMAGEM:
			_quiz.capaImagem = res as Texture2D
			%PreviewImage.texture = res as Texture2D
			%PreviewImage.visible = true
			%PreviewPlaceholder.visible = false
			%BotaoCapaImagem.text = "Alterar Capa"
			_apply_filled_media_btn(%BotaoCapaImagem)
		DialogTarget.SOM_CORRETO:
			_quiz.somCorreto = res as AudioStream
			_apply_filled_slot(%SomCorretoSlot)
			%BotaoReproduzirSomCorreto.visible = true
			%BotaoLimparSomCorreto.visible = true
		DialogTarget.SOM_ERRADO:
			_quiz.somErrado = res as AudioStream
			_apply_filled_slot(%SomErradoSlot)
			%BotaoReproduzirSomErrado.visible = true
			%BotaoLimparSomErrado.visible = true
		DialogTarget.CALLBACK:
			_pending_callback.call(res)

func _collect_quiz_data() -> void:
	_quiz.tituloTexto = %TituloEdit.text.strip_edges()
	var tags_raw: PackedStringArray = %TagsEdit.text.split(",")
	var tags_clean: Array[String] = []
	for t in tags_raw:
		var stripped := t.strip_edges()
		if not stripped.is_empty():
			tags_clean.append(stripped)
	_quiz.tagsTexto = PackedStringArray(tags_clean)
	_quiz.perguntasArray.clear()
	for card in %PerguntasContainer.get_children():
		_quiz.perguntasArray.append(card.collect_data())

func _has_valid_tags(raw: String) -> bool:
	for t in raw.split(","):
		if not t.strip_edges().is_empty():
			return true
	return false

func _on_titulo_focus_exited() -> void:
	if %TituloEdit.text.strip_edges().is_empty():
		%TituloEdit.add_theme_stylebox_override("normal", _field_error_style)
		%TituloEdit.add_theme_stylebox_override("focus", _field_error_style)
		_titulo_error.visible = true
	else:
		%TituloEdit.add_theme_stylebox_override("normal", _field_normal_style)
		%TituloEdit.add_theme_stylebox_override("focus", _field_normal_style)
		_titulo_error.visible = false

func _on_tags_focus_exited() -> void:
	if not _has_valid_tags(%TagsEdit.text):
		%TagsEdit.add_theme_stylebox_override("normal", _field_error_style)
		%TagsEdit.add_theme_stylebox_override("focus", _field_error_style)
		_tags_error.visible = true
	else:
		%TagsEdit.add_theme_stylebox_override("normal", _field_normal_style)
		%TagsEdit.add_theme_stylebox_override("focus", _field_normal_style)
		_tags_error.visible = false

func _validate_all() -> Array[String]:
	var errors: Array[String] = []
	if %TituloEdit.text.strip_edges().is_empty():
		errors.append("Título do quiz está vazio")
		%TituloEdit.add_theme_stylebox_override("normal", _field_error_style)
		%TituloEdit.add_theme_stylebox_override("focus", _field_error_style)
		_titulo_error.visible = true
	else:
		%TituloEdit.add_theme_stylebox_override("normal", _field_normal_style)
		%TituloEdit.add_theme_stylebox_override("focus", _field_normal_style)
		_titulo_error.visible = false
	if not _has_valid_tags(%TagsEdit.text):
		errors.append("Adicione pelo menos uma tag")
		%TagsEdit.add_theme_stylebox_override("normal", _field_error_style)
		%TagsEdit.add_theme_stylebox_override("focus", _field_error_style)
		_tags_error.visible = true
	else:
		%TagsEdit.add_theme_stylebox_override("normal", _field_normal_style)
		%TagsEdit.add_theme_stylebox_override("focus", _field_normal_style)
		_tags_error.visible = false
	var cards := %PerguntasContainer.get_children()
	if cards.is_empty():
		errors.append("O quiz deve ter pelo menos uma pergunta")
	else:
		for i in cards.size():
			errors.append_array(cards[i].validate(i + 1))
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

func _on_botao_salvar_pressed() -> void:
	_collect_quiz_data()
	var errors := _validate_all()
	if not errors.is_empty():
		_show_toast(errors)
		return
	var path := _quiz_path
	if path.is_empty():
		var titulo := _quiz.tituloTexto
		if titulo.is_empty():
			titulo = "quiz_sem_titulo"
		path = "user://Resources/Quizes/" + titulo.replace(" ", "_") + ".tres"
	var cc := get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	cc.saveQuiz(_quiz, path)
	_go_back()

func _on_botao_voltar_pressed() -> void:
	_go_back()

func _go_back() -> void:
	get_tree().get_root().get_child(0).get_node("ControladorAudio").stop()
	var cm := get_tree().get_root().get_child(0).get_node("ControladorMenus")
	cm.add_child(load("res://Scenes/MainMenuEditor.tscn").instantiate())
	queue_free()

func _on_botao_adicionar_pergunta_pressed() -> void:
	_add_pergunta_card()

func _on_botao_titulo_audio_pressed() -> void:
	_dialog_target = DialogTarget.TITULO_AUDIO
	%FileDialog.filters = PackedStringArray(["*.mp3,*.wav,*.ogg ; Áudio"])
	%FileDialog.popup_centered_ratio(0.85)

func _on_botao_capa_imagem_pressed() -> void:
	_dialog_target = DialogTarget.CAPA_IMAGEM
	%FileDialog.filters = PackedStringArray(["*.png,*.jpg,*.jpeg ; Imagem"])
	%FileDialog.popup_centered_ratio(0.85)

func _on_botao_som_correto_pressed() -> void:
	_dialog_target = DialogTarget.SOM_CORRETO
	%FileDialog.filters = PackedStringArray(["*.mp3,*.wav,*.ogg ; Áudio"])
	%FileDialog.popup_centered_ratio(0.85)

func _on_botao_som_errado_pressed() -> void:
	_dialog_target = DialogTarget.SOM_ERRADO
	%FileDialog.filters = PackedStringArray(["*.mp3,*.wav,*.ogg ; Áudio"])
	%FileDialog.popup_centered_ratio(0.85)
