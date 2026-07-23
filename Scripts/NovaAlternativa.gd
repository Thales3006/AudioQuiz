extends Control


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func updateAlternativa():
	print($AltCorr.button_pressed)
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateQuestionAlternatives($TituloHBox/AspectRatioContainer2/TituloBarra/LineEdit.text, $AltCorr.button_pressed)
