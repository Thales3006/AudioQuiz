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
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.say("Bem-vindo ao Áudio Quiz.")
	if ca.soundOn:
		await ca.tts_finished
		await get_tree().create_timer(0.2).timeout
	ca.say("Use Enter para prosseguir.")
	if ca.soundOn:
		await ca.tts_finished
	ca.say("e setas cima e baixo para mudar a seleção.")
	if ca.soundOn:
		await ca.tts_finished
		await get_tree().create_timer(0.2).timeout
	ca.say("Seleção atual: Iniciar")

func _announce():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Seleção atual: Iniciar")
