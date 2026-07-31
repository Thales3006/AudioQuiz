extends Control

static var _welcomed := false

func _ready():
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.begin_scene()
	if not _welcomed:
		_welcomed = true
		ca.say_blocking("Bem-vindo ao Áudio Quiz. Aperte Enter para prosseguir, setas para mudar a seleção. Seleção atual: Iniciar.")
	else:
		call_deferred("_announce")

func _input(event: InputEvent) -> void:
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	if ca.is_locked():
		get_viewport().set_input_as_handled()

func _announce():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Seleção atual: Iniciar")
