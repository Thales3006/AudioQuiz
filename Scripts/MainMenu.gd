extends Control

static var _welcomed := false

func _ready():
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.begin_scene()
	if not _welcomed:
		_welcomed = true
		call_deferred("_welcome")
	else:
		call_deferred("_announce")

func _welcome():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Bem-vindo ao Áudio Quiz. Aperte Enter para prosseguir, setas para mudar a seleção. Seleção atual: Iniciar.")

func _announce():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Seleção atual: Iniciar")
