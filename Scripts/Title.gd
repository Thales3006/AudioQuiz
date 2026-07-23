extends Control


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	pass
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("bem-vindo ao áudio quiz!")

func _input(event):
	if event is InputEventMouseButton and event.is_pressed():
		get_parent().add_child(load("res://Scenes/MainMenu.tscn").instantiate())
		print("menu principal mouse")
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("começar")
		get_parent().remove_child(self)
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER:
			get_parent().add_child(load("res://Scenes/MainMenu.tscn").instantiate())
			print("menu principal enter")
			get_tree().get_root().get_child(0).get_node("ControladorAudio").say("começar")
			get_parent().remove_child(self)
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			print("fechar")
			get_tree().get_root().get_child(0).get_node("ControladorAudio").say("sair")
			get_tree().quit()


func _on_gui_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER:
			get_parent().add_child(load("res://Scenes/MainMenu.tscn").instantiate())
			print("menu principal enter")
			get_tree().get_root().get_child(0).get_node("ControladorAudio").say("começar")
			get_parent().remove_child(self)
