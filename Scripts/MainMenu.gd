extends Control

const _DESC := "Tela do menu principal. O fundo tem um gradiente roxo. O título principal fica à esquerda e, à direita, quatro botões amarelos empilhados na vertical: Iniciar, Opções, Sobre e Sair."

static var _welcomed := false
var _welcoming := false

func _ready():
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.begin_scene()
	if not _welcomed:
		_welcomed = true
		call_deferred("_welcome")
	else:
		call_deferred("_announce")

func _input(event: InputEvent) -> void:
	if not _welcoming:
		return
	if event.is_action("ui_up") or event.is_action("ui_down") or \
			event.is_action("ui_left") or event.is_action("ui_right") or \
			event.is_action("ui_accept"):
		get_viewport().set_input_as_handled()

func _welcome():
	_welcoming = true
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	if not ca.soundOn:
		_welcoming = false
		return
	ca.say_blocking("Bem-vindo ao Áudio Quiz.")
	await ca.tts_finished
	await get_tree().create_timer(0.2).timeout
	if not is_instance_valid(self):
		return
	ca.say_blocking(_DESC)
	await ca.tts_finished
	if not is_instance_valid(self):
		return
	await get_tree().create_timer(0.2).timeout
	ca.say_blocking("Atenção para as instruções:")
	await ca.tts_finished
	await get_tree().create_timer(0.2).timeout
	ca.say_blocking("Use Enter para prosseguir.")
	await ca.tts_finished
	ca.say_blocking("e setas cima e baixo para mudar a seleção.")
	await ca.tts_finished
	if not is_instance_valid(self):
		return
	_welcoming = false
	ca.say("Seleção atual: Iniciar")

func _announce():
	_welcoming = true
	var ca = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	ca.say_blocking(_DESC)
	await ca.tts_finished
	if not is_instance_valid(self):
		return
	_welcoming = false
	ca.say("Seleção atual: Iniciar")
