# this is the BIOS of the computer, it is responsible for loading the operating system,
# and for initializing the computer's hardware.
class_name BIOS
extends CanvasLayer

@export var version : String = "1.0.0"

@export var boot_into : Node


var tween : Tween

func _ready() -> void:
	visible = true
	if tween is Tween:
		if tween.is_running():
			tween.kill()
	tween = create_tween()
	tween.tween_property($Terminal/Terminal, "visible_ratio", 1.0, 5).from(0)
	tween.chain()
	tween.tween_interval(1)
	tween.finished.connect(_on_boot_finished)
	tween.play()


func _on_boot_finished():
	visible = false
	if not is_instance_valid(boot_into):
		return

	boot_into.show()

	if boot_into.has_property(&"process_mode"):
		boot_into.process_mode = Node.PROCESS_MODE_PAUSABLE
