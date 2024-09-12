# this is the BIOS of the computer, it is responsible for loading the operating system,
# and for initializing the computer's hardware.
class_name BIOS
extends Node

@export var version : String = "1.0.0"

var bios_scene = load("res://addons/liblast_framework/device/computer/bios/bios.tscn")

var computer : Computer

func _init(loaded_from : Computer):
	computer = loaded_from



func check_devices():
	for device in computer.device_list:
		if device is Display:
			device.change_display(bios_scene)
