extends TextureButton


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_pressed():
	print_debug("pressed")
	self.modulate = Color(0.160784, 0.878431, 0.235295)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Selecionado: Retornar")
	get_tree().get_root().get_child(0).get_node("ControladorMenus").add_child(load("res://Scenes/MainMenu.tscn").instantiate())
	get_tree().get_root().get_child(0).get_node("ControladorMenus").get_node("SelecaoQuizMenu").queue_free()


func _on_button_down():
	self.modulate = Color(0.615686, 0.615686, 0.486276)


func _on_button_up():
	self.modulate = Color(1, 1, 1)


func _on_focus_entered():
	self.modulate = Color(0.615686, 0.615686, 0.486276)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Retornar")


func _on_focus_exited():
	self.modulate = Color(1, 1, 1)
