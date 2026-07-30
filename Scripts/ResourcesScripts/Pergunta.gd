extends Resource
class_name Pergunta


@export var enunciadoTexto: String
@export var enunciadoAudio: AudioStream
@export var enunciadoImagem: Texture2D
@export var imagemDescricaoTexto: String
@export var imagemDescricaoAudio: AudioStream
@export var enunciadoVideo: VideoStream
@export var alternativasTexto: Array[String]
@export var alternativasCorretas: Array[bool]
@export var alternativasAudios: Array[AudioStream]



func _ready():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
