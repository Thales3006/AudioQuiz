extends LineEdit


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	self.grab_focus() # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass


func _on_LineEdit_text_entered(new_text):
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateQuizField("tituloTexto", new_text)


func _on_LineEdit_focus_exited():
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateQuizField("tituloTexto", self.text)


func _on_LineEdit_focus_entered():
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Campo: título do quiz")


func _on_LineEdit_gui_input(event):
	if event is InputEventKey and event.pressed:
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say(char(event.get_unicode()))
