extends Node

var centerLedPwm = 0.0
var isCenterLedRising = true
var centerLedStep = 0.5

func _process(delta):
	var currentStep = delta * centerLedStep
	if isCenterLedRising:
		centerLedPwm += currentStep
	else:
		centerLedPwm -= currentStep
	
	if centerLedPwm > 1:
		centerLedPwm = 1
		isCenterLedRising = false
	elif centerLedPwm < 0:
		centerLedPwm = 0
		isCenterLedRising = true
	RpiGpio.emit_signal("CenterLedUpdate", centerLedPwm)
