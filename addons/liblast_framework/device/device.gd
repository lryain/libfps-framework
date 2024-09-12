# base class for all devices
# devices are objects that can be used by the character
class_name Device
extends Node


## connecting the device to another host device
@export var connection : Device : set = connection_changed
var is_connected : bool = false

func connection_changed(new_connection : Device):
	connection = new_connection

	if new_connection == null:
		is_connected = false
	else:
		is_connected = true
