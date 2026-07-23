extends TextureRect

signal step_changed(step: int)

var stepCount = 5
var currentStep = 5

# Called when the node enters the scene tree for the first time.
func _ready():
	updateSteps()

func setStep(step: int):
	currentStep = clamp(step, 0, stepCount)
	updateSteps()
	emit_signal("step_changed", currentStep)


func updateSteps():
	for i in get_children():
		pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
