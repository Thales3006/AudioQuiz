extends Control

func _ready():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say(
		"Bem-vindo ao Áudio Quiz. Aperte Enter para prosseguir, setas para mudar a seleção. Seleção atual: Iniciar."
	)
