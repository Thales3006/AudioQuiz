extends TextureButton


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass


func _on_TextureButton_pressed():
	print_debug("pressed")
	self.modulate = Color(0.615686, 0.615686, 0.486275)


func _on_TextureButton_button_down():
	self.modulate = Color(0.615686, 0.615686, 0.486275)


func _on_TextureButton_button_up():
	self.modulate = Color(1, 1, 1)
