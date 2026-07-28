extends Control

const PerguntaCardScene = preload("res://Scenes/QuizEditorPerguntaCard.tscn")

var _quiz: Quiz = null
var _quiz_path: String = ""
var _pending_callback: Callable

enum DialogTarget { TITULO_AUDIO, CAPA_IMAGEM, SOM_CORRETO, SOM_ERRADO, CALLBACK }
var _dialog_target: DialogTarget = DialogTarget.TITULO_AUDIO

func setup(quiz: Quiz, path: String) -> void:
	_quiz = quiz
	_quiz_path = path

func _ready() -> void:
	if _quiz == null:
		_quiz = Quiz.new()
	_apply_styles()
	_populate_quiz_info()
	_populate_perguntas()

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
	for edit in [%TituloEdit, %TagsEdit]:
		_apply_field_style(edit)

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

func _apply_field_style(edit: LineEdit) -> void:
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
		_add_pergunta_card(p)

func _add_pergunta_card(pergunta: Pergunta = null) -> void:
	if pergunta == null:
		pergunta = Pergunta.new()
	var card := PerguntaCardScene.instantiate()
	card.setup(pergunta)
	card.delete_requested.connect(_on_pergunta_delete_requested.bind(card))
	card.media_requested.connect(_on_pergunta_media_requested)
	%PerguntasContainer.add_child(card)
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

func _on_botao_salvar_pressed() -> void:
	_collect_quiz_data()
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
