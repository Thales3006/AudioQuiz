extends Control


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	var cc = get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz")
	if cc.QuizNovo == null:
		cc.newQuiz()
	$TituloHBox.get_node("AspectRatioContainer2").get_child(0).get_child(0).set_text(cc.QuizNovo.tituloTexto)
	var tags = ",".join(cc.QuizNovo.tagsTexto)
	$TagsHBox.get_node("AspectRatioContainer2").get_child(0).get_child(0).set_text(tags)
	#get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").createQuiz()


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
