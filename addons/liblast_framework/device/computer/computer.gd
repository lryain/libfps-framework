class_name Computer
extends Device


@export var device_list : Array[Device]
@export var storage_drives : Array[StorageDrive]
@export var is_powered_on := false

@export var video_signal : SubViewport

signal powered_on
signal powered_off


func _ready():
	powered_on.connect(initialize_devices)


func initialize_devices():
	for device in device_list:
		device.connect_device_to(self)

func switch_on():
	is_powered_on = true
	powered_on.emit()
	print("COMPUTER ON")


func switch_off():
	is_powered_on = false
	powered_off.emit()
	print("COMPUTER OFF")

## interact with a raycast:
func interact(user : Character):
	## something like
	if is_powered_on:
		switch_off()
	else:
		switch_on()
