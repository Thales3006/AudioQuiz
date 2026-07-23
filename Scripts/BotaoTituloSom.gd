extends TextureButton


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass


func _on_SomTituloBotao_pressed():
	print_debug("pressed")
	self.modulate = Color(0.615686, 0.615686, 0.486275)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Abrindo seleção de arquivo")
	get_tree().get_root().get_child(0).get_node("ControladorDialog").chooseFile("tituloAudio")


func _on_SomTituloBotao_button_down():
	self.modulate = Color(0.615686, 0.615686, 0.486275)


func _on_SomTituloBotao_button_up():
	self.modulate = Color(1, 1, 1)


func _on_SomTituloBotao_focus_entered():
	self.modulate = Color(0.160784, 0.878431, 0.235294)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Escolher áudio do título")


func _on_SomTituloBotao_focus_exited():
	self.modulate = Color(1, 1, 1)
