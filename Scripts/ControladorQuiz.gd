extends Node

@export var QuizSelecionado : Quiz

signal perguntaSelecionada(pergunta:Pergunta)

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func loadQuiz(path):
	QuizSelecionado = ResourceLoader.load(path)
	
func loadQuestion():
	pass
