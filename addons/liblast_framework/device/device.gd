# base class for all devices
# devices are objects that can be used by the character
class_name Device
extends Node


## connecting the device to another host device
@export var connection : Device : set = connect_device_to
var is_connected : bool = false

signal connected
signal disconencted

func connect_device_to(new_connection : Device):
	connection = new_connection

	if new_connection == null:
		is_connected = false
		connected.emit()
	else:
		is_connected = true
		disconencted.emit()
