extends TextureRect

signal step_changed(step: int)

@export var volumeType: String = "voz"
@export var grabFocusOnReady: bool = false
@export var buttonMenos: NodePath
@export var buttonMais: NodePath

var stepCount = 5
var currentStep = 5
var isFocused: bool = false

func _ready():
	focus_mode = FOCUS_ALL
	var audio = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	if volumeType == "voz":
		currentStep = clamp(audio.volume_tts / 40, 0, stepCount)
	elif volumeType == "velocidade":
		currentStep = audio.speed_step
	updateSteps()
	if grabFocusOnReady:
		call_deferred("grab_focus")

func _notification(what):
	if what == NOTIFICATION_FOCUS_ENTER:
		isFocused = true
		updateSteps()
		_setButtonColor(Color(0.160784, 0.878431, 0.235294))
		var label = "Volume da voz" if volumeType == "voz" else ("Velocidade da voz" if volumeType == "velocidade" else "Volume dos efeitos")
		get_tree().get_root().get_child(0).get_node("ControladorAudio").say(
			label + ". Seta esquerda e direita para alterar."
		)
	elif what == NOTIFICATION_FOCUS_EXIT:
		isFocused = false
		updateSteps()
		_setButtonColor(Color(1, 1, 1))

func _gui_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_LEFT:
			setStep(currentStep - 1)
			accept_event()
		elif event.keycode == KEY_RIGHT:
			setStep(currentStep + 1)
			accept_event()

func setStep(step: int):
	currentStep = clamp(step, 0, stepCount)
	updateSteps()
	applyVolume()
	emit_signal("step_changed", currentStep)
	get_tree().get_root().get_child(0).get_node("ControladorAudio").say(str(currentStep))

func updateSteps():
	var hbox = get_node_or_null("MarginContainer/HBoxContainer")
	if hbox == null:
		return
	var activeColor = Color(0.160784, 0.878431, 0.235294) if isFocused else Color(1, 1, 1)
	for i in range(hbox.get_child_count()):
		if i < currentStep:
			hbox.get_child(i).modulate = activeColor
		else:
			hbox.get_child(i).modulate = Color(0.3, 0.3, 0.3)

func applyVolume():
	var audio = get_tree().get_root().get_child(0).get_node("ControladorAudio")
	if volumeType == "voz":
		audio.volume_tts = currentStep * 40
		audio.save_config()
	elif volumeType == "velocidade":
		audio.speed_step = currentStep
		audio.save_config()
	else:
		if currentStep == 0:
			AudioServer.set_bus_volume_db(0, -80.0)
		else:
			AudioServer.set_bus_volume_db(0, linear_to_db(currentStep / float(stepCount)))

func _setButtonColor(color: Color):
	if not buttonMenos.is_empty():
		get_node(buttonMenos).modulate = color
	if not buttonMais.is_empty():
		get_node(buttonMais).modulate = color

func _on_menos_pressed():
	setStep(currentStep - 1)

func _on_mais_pressed():
	setStep(currentStep + 1)
