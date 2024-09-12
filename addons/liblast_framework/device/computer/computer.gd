class_name Computer
extends Device


@export var device_list : Array[Device]

@export var powered := false

signal set_powered(value : bool)


var bios = BIOS.new(self)
var bios_loaded := false
# this is the computer's main loop
func _process(delta):
	if powered:
		
		if bios_loaded:
			pass
		else:
			bios.check_devices()
			bios_loaded = true
	
	else:
		return


func initialize_devices():
	for device in device_list:
		device.connection_changed(self)

func switch_on():
	powered = true
	set_powered.emit(powered)
	print("COMPUTER ON")

func switch_off():
	powered = false
	set_powered.emit(powered)
	print("COMPUTER OFF")

## interact with a raycast:
func interact(user : Character):
	## something like 
	if powered:
		switch_off()
	else:
		switch_on()

	#print(user, " interacted with ", self.name)
