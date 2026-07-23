extends Node

#var voices = DisplayServer.tts_get_voices_for_language("pt")
#var voice_id = voices[0]

# Called when the node enters the scene tree for the first time.
func _ready():
	pass
	add_child(load("res://Scenes/Title.tscn").instantiate())
	#add_child(load("res://Scenes/MainMenu.tscn").instance())

func loadQuizes():
	pass
