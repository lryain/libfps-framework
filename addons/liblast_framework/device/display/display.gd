## A component to handle displays.
## drop this script on a MeshInstance3D with a plane, or use it another way..
class_name Display
extends Device

var content : PackedScene

func _ready():
	if connection is Computer:
		connection as Computer
		#connection.powered_on.connect(computer_powered)
		#connection.powered_off.connect(computer_shutdown)
		#connection.connected.connect(computer_connected)
		#connection.disconencted.connect(computer_disconnected)


#func computer_powered():
