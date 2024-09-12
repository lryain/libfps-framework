## A component to handle displays.
## drop this script on a MeshInstance3D with a plane, or use it another way..
class_name Display
extends Device

## the mesh can be "self", or another node somewhere else.
var computer : Computer 


@export var viewport : SubViewport
@export var content : Control
@export var missing_content : CanvasItem
@export var no_connection : CanvasItem

var has_content = false

func _ready():
	if connection is Computer:
		computer = connection

func change_display(new_content):
	if new_content is PackedScene:
		new_content = new_content.instantiate(computer)

	missing_content.hide()
	no_connection.hide()
	content.add_child(new_content)
