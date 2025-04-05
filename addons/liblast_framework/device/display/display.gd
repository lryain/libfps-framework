## A component to handle displays.
class_name Display
extends Device

@onready var content_no_connection = preload("res://addons/liblast_framework/device/display/no_connection.tscn")
@onready var content_missing_content = preload("res://addons/liblast_framework/device/display/missing_content.tscn")

var resolution : Vector2i = Vector2i(1280,720)

var content : PackedScene:
	set = _set_content


var video_signal : SubViewport:
	set = _set_video_signal

var _viewport_texture : ViewportTexture


func _set_content(value):
	if value == content:
		return false

	# remove old content

	for child in %Content.get_children():
		child.queue_free()

	if content is not PackedScene:
		content = content_missing_content

	content = value

	%Content.add_child(content.instantiate())
	%Content.show()
	%Content.process_mode = Node.PROCESS_MODE_PAUSABLE

	_viewport_texture.viewport_path = $SubViewport.get_path()
	#$Mesh.mesh.material.set_shader_parameter("texture_emission", _viewport_texture)

	#var new_texture = ViewportTexture.new()
	#new_texture.viewport_path = $SubViewport.get_path()
#
	#$Mesh.material.set_shader_parameter("texture_emission", new_texture)


func _set_video_signal(value):
	#if value is SubViewport and
		#return false
#
	#if value == video_signal:
		#return false

	%Content.hide()
	%Content.process_mode = Node.PROCESS_MODE_DISABLED

	# deactivate disconnected viewport (to savew on processing)
	if video_signal is SubViewport:
		video_signal.process_mode = Node.PROCESS_MODE_DISABLED

	# activate newly assigned viewport
	video_signal = value
	video_signal.process_mode = Node.PROCESS_MODE_PAUSABLE

	_viewport_texture.viewport_path = video_signal.get_path()

	#$Mesh.mesh.material.set_shader_parameter("texture_emission", _viewport_texture)


func _ready():
	_viewport_texture = $Mesh.mesh.material.get_shader_parameter("texture_emission")

	#content = content_no_connection.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)

	if connection is Computer:
		connection as Computer
		connection.powered_on.connect(_on_computer_powered)
		connection.powered_off.connect(_on_computer_shutdown)
		connection.connected.connect(_on_computer_connected)
		connection.disconencted.connect(_on_computer_disconnected)


func _on_computer_powered():
	video_signal = connection.video_signal


func _on_computer_shutdown():
	content = content_no_connection


func _on_computer_connected():
	pass

func _on_computer_disconnected():
	pass
