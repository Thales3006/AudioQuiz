extends TextureButton


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():

	if get_tree().get_root().get_child(0).get_node("ControladorAudio") == null:
		print("testando menu")
		return
	print(get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn)
	if get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn == false:
		self.modulate = Color(0.615686, 0.615686, 0.486275)
		print("som desligado")
	else:
		print("som ligado")
		self.modulate = Color(1, 1, 1)


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass


func _on_AudioOnOff_pressed():
	
	if get_tree().get_root().get_child(0).get_node("ControladorAudio") == null:
		print("testando menu")
		return
	print(get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn)
	if get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn == false:
		self.modulate = Color(1, 1, 1)
		print("som ligado")
		get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn = true
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("áudio ligado. aperte o botão novamente para desligar o áudio.")
	else:
		print("som desligado")
		self.modulate = Color(0.615686, 0.615686, 0.486275)
		get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn = false
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("áudio desligado. aperte o botão novamente para ligar o áudio.")


func _on_AudioOnOff_focus_entered():
	self.modulate = Color(0.160784, 0.878431, 0.235294)
	if get_tree().get_root().get_child(0).get_node("ControladorAudio") == null:
		print("testando menu")
		return
	if get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn == false:
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("áudio desligado. aperte o botão novamente para ligar o áudio.")
	else:
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("áudio ligado. aperte o botão novamente para desligar o áudio.")


func _on_AudioOnOff_focus_exited():

	if get_tree().get_root().get_child(0).get_node("ControladorAudio") == null:
		print("testando menu")
		return
	print(get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn)
	if get_tree().get_root().get_child(0).get_node("ControladorAudio").soundOn == false:
		self.modulate = Color(0.615686, 0.615686, 0.486275)
		print("som desligado")
	else:
		print("som ligado")
		self.modulate = Color(1, 1, 1)
