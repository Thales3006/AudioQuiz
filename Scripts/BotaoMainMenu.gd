extends TextureButton


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	self.grab_focus()


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass


func _on_pressed():
	print_debug("pressed")
	self.modulate = Color(0.615686, 0.615686, 0.486275)
	print("entrar menu principal editor")
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Voltando ao menu principal")
	get_tree().get_root().get_child(0).get_node("ControladorMenus").add_child(load("res://Scenes/MainMenu.tscn").instantiate())
	get_tree().get_root().get_child(0).get_node("ControladorMenus").get_node("Opcoes").queue_free()

func _on_button_down():
	self.modulate = Color(0.615686, 0.615686, 0.486275)



func _on_button_up():
	self.modulate = Color(1, 1, 1)


func _on_focus_entered():
	self.modulate = Color(0.160784, 0.878431, 0.235294)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Voltar ao menu principal")


func _on_focus_exited():
	self.modulate = Color(1, 1, 1)
