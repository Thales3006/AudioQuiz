extends Control

static var _welcomed := false

func _ready():
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.begin_scene()
	if not _welcomed:
		_welcomed = true
		ca.say("Bem-vindo ao Áudio Quiz. Aperte Enter para prosseguir, setas para mudar a seleção. Seleção atual: Iniciar.")
	else:
		call_deferred("_announce")

func _announce():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Seleção atual: Iniciar")
