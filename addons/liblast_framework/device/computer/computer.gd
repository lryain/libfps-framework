class_name Computer
extends Device


@export var device_list : Array[Device]
@export var storage_drives : Array[StorageDrive]


@export var powered := false

signal powered_on
signal powered_off


func _ready():
	powered_on.connect(initialize_devices)


func initialize_devices():
	for device in device_list:
		device.connect_device_to(self)

func switch_on():
	powered = true
	powered_on.emit()
	print("COMPUTER ON")

func switch_off():
	powered = false
	powered_off.emit()
	print("COMPUTER OFF")

## interact with a raycast:
func interact(user : Character):
	## something like 
	if powered:
		switch_off()
	else:
		switch_on()
