extends Control

@export var trigger_event: InputEvent

@onready var default_trigger_event_label_text = %TriggerEventLabel.text
@onready var default_controller_label_text = %ControllerLabel.text

var learning_trigger: bool = false
var found_controller: bool = false

func _on_learn_trigger_button_toggled(toggled_on: bool) -> void:
	learning_trigger = true
	%TriggerEventLabel.text = "press new trigger button now!"


func _ready() -> void:
	detect_controllers()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return

	log_and_pass("Input event: %s" % event.as_text())
	if learning_trigger and (event is InputEventJoypadButton or event is InputEventAction or\
			event is InputEventKey or event is InputEventMouseButton or event is InputEventMIDI or\
			event is InputEventJoypadMotion):
		trigger_event = event
		learning_trigger = false
		%TriggerEventLabel.text = log_and_pass(default_trigger_event_label_text % trigger_event.as_text())
	elif trigger_event is InputEvent:
		if event.as_text() == trigger_event.as_text():
			trigger_vibration()
	else:
		log_and_pass("input unused")


func _on_trigger_button_pressed() -> void:
	trigger_vibration()


func detect_controllers():
	if found_controller and Input.get_connected_joypads().size() > 0:
		return
	else:
		found_controller = false
	%ControllerLabel.text = log_and_pass("detecting controller...")

	var joys = Input.get_connected_joypads()
	if joys.size() > 0:
		if Input.is_joy_known(0):
			%ControllerLabel.text = log_and_pass(default_controller_label_text % Input.get_joy_name(0))
			found_controller = true
		if not Input.is_joy_known(0):
			%ControllerLabel.text = log_and_pass(default_controller_label_text % "unknown")
			found_controller = true
	else:
		%ControllerLabel.text = log_and_pass("no controllers detected")

func trigger_vibration():
	log_and_pass("triggered vibration: weak: %0.2f strong: %0.2f duration: %0.3f" % [%WeakA.value, %StrongA.value, %Duration.value])
	Input.stop_joy_vibration(0)
	Input.start_joy_vibration(0,%WeakA.value, %StrongA.value, %Duration.value)



func _on_find_controller_timer_timeout() -> void:
	detect_controllers()

## logs the message and passes it through
func log_and_pass(x: Variant):
	%Log.newline()
	%Log.append_text(var_to_str(x))
	return x
