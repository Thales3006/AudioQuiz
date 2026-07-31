extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	get_tree().get_root().get_child(0).get_node("ControladorAudio").begin_scene()

func setPontuacao(pontos:int, total:int):
	$PontuacaoLabel.text = "[center]Sua pontuação:\n\n" + str(pontos) + " de " + str(total) + "[/center]"
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say("Quiz concluído. Pontuação: " + str(pontos) + " de " + str(total) + " perguntas.")
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
