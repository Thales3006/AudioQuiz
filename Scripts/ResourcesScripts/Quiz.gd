extends Resource
class_name Quiz

@export var tituloTexto: String
@export var tituloAudio: AudioStream
@export var tagsTexto: PackedStringArray
@export var capaImagem: Texture2D
@export var somCorreto: AudioStream
@export var somErrado: AudioStream
@export var perguntasArray: Array[Pergunta]
