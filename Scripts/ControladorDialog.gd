extends Node


var text
var field

# Called when the node enters the scene tree for the first time.
func _ready():
	print(text)
	pass # Replace with function body.


func chooseFile(type):
	field = type
	$FDLoad.popup()
	
func chooseFile2(type):
	field = type
	$FDLoad2.popup()
	
func chooseFile3(type):
	field = type
	$FDLoad3.popup()
	
func updateQuizData():
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateQuizField(field, text)

func _on_FileDialog_file_selected(path):
	text = path
	print(path)
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateQuizField(field, text)



func _on_FDLoad2_file_selected(path):
	text = path
	print(path)
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateQuestionField(field, text)


func _on_FDLoad3_file_selected(path):
	text = path
	print_debug(path)
	get_tree().get_root().get_child(0).get_node("ControladorCriacaoQuiz").updateNovaAlternativaAudio(text)
