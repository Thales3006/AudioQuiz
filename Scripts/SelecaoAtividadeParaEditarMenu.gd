extends Control

const ContainerScene = preload("res://Scenes/SelecaoQuizAtividadeContainer.tscn")
var pasta = "res://Resources/Atividades/"

func loadResources(dir_path: String) -> void:
	var dir = DirAccess.open(dir_path)
	if not dir:
		push_warning("SelecaoAtividadeParaEditarMenu: could not open: " + dir_path)
		return
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if not file_name.begins_with(".") and not dir.current_is_dir() and file_name.ends_with(".tres"):
			var resource = ResourceLoader.load(dir_path + file_name)
			if resource != null and resource is Atividade:
				var container = ContainerScene.instantiate()
				container.get_node("NomeQuiz").bbcode_text = resource.tituloTexto
				container.get_node("Imagem").texture = resource.capaImagem
				container.path = dir_path + file_name
				container._cached_resource = resource
				container.modo = "editar_atividade"
				container.get_node("TagsQuiz").bbcode_text = \
					",".join(resource.tagsTexto) if not resource.tagsTexto.is_empty() else " "
				$TextureRect/ScrollContainer/GridContainer.add_child(container)
			else:
				push_warning("SelecaoAtividadeParaEditarMenu: skipping non-Atividade resource: " + file_name)
		file_name = dir.get_next()

func _ready() -> void:
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.stop()
	ca.show_loading()
	call_deferred("_load_and_init")

func _load_and_init() -> void:
	loadResources(pasta)
	loadResources("user://Resources/Atividades/")
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.hide_loading()
	if $TextureRect/ScrollContainer/GridContainer.get_child_count() == 0:
		$Voltar.call_deferred("grab_focus")
	else:
		$TextureRect/ScrollContainer/GridContainer.get_child(0).get_node("Botao").call_deferred("grab_focus")
	call_deferred("_warm_editor_cache")

func _warm_editor_cache() -> void:
	ResourceLoader.load_threaded_request("res://Scenes/NovaAtividade.tscn")
