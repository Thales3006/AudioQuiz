extends Node


# Declare member variables here. Examples:
# var a = 2
# var b = "text"
@export var QuizNovo : Quiz
@export var PerguntaNova : Pergunta
@export var NovaAlternativaAudio: Resource
@export var AtividadeNova: Atividade
var QuizNovoPath: String = ""


# Called when the node enters the scene tree for the first time.
func _ready():
	pass


func newQuiz():
	print("new quiz resource")
	QuizNovo = Quiz.new()
	print(QuizNovo.tituloAudio)
	#print(QuizNovo.tituloTexto)
	#ResourceSaver.save("res://Resources/Quizes/" + QuizNovo.tituloTexto + ".tres", QuizNovo)
# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass

func updateQuizField(field, text):
	print(text)
	match field:
		"tituloTexto":
			QuizNovo.tituloTexto = text
		"tituloAudio":
			QuizNovo.tituloAudio = load(text)
		"tagsTexto":
			QuizNovo.tagsTexto = PackedStringArray(text.split(","))
		"capaImagem":
			QuizNovo.capaImagem = load(text)
		"somCorreto":
			QuizNovo.somCorreto = load(text)
		"somErrado":
			QuizNovo.somErrado = load(text)
#	QuizNovo.field = text
	#QuizNovo.tituloTexto = "testando "
	#ResourceSaver.save("res://Resources/Quizes/" + QuizNovo.tituloTexto.replace(" ","_") + ".tres", QuizNovo)

func newQuestion():
	print("new question resource")
	PerguntaNova = Pergunta.new()
	print(PerguntaNova.enunciadoTexto)

func updateQuestionField(field, text):
	print(text)
	match field:
		"enunciadoTexto":
			PerguntaNova.enunciadoTexto = text
		"enunciadoAudio":
			PerguntaNova.enunciadoAudio = load(text)
		"enunciadoImagem":
			PerguntaNova.enunciadoImagem = load(text)
		"enunciadoVideo":
			PerguntaNova.enunciadoVideo = load(text)

func updateQuestionAlternatives(text, value):
	print("atualizar alternativas")
	PerguntaNova.alternativasTexto.append(text)
	PerguntaNova.alternativasCorretas.append(value)
	PerguntaNova.alternativasAudios.append(NovaAlternativaAudio)

func updateNovaAlternativaAudio(text):
	NovaAlternativaAudio = load(text)
	print_debug("\n" + text + "\n")
	
func saveQuestion():
	var path = "user://Resources/Perguntas/" + PerguntaNova.enunciadoTexto.replace(" ","_") + ".tres"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://Resources/Perguntas"))
	ResourceSaver.save(PerguntaNova, path)
	QuizNovo.perguntasArray.append(ResourceLoader.load(path))

func saveQuiz(quiz: Quiz, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://Resources/Quizes"))
	ResourceSaver.save(quiz, path)

func saveNewQuiz():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://Resources/Quizes"))
	ResourceSaver.save(QuizNovo, "user://Resources/Quizes/" + QuizNovo.tituloTexto.replace(" ","_") + ".tres")

func loadExistingQuiz(path):
	QuizNovo = ResourceLoader.load(path)

func newAtividade():
	AtividadeNova = Atividade.new()

func loadExistingAtividade(path):
	AtividadeNova = ResourceLoader.load(path)

func saveAtividade():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://Resources/Atividades"))
	var nome = AtividadeNova.tituloTexto.replace(" ", "_")
	if nome.is_empty():
		nome = "atividade_sem_titulo"
	ResourceSaver.save(AtividadeNova, "user://Resources/Atividades/" + nome + ".tres")
