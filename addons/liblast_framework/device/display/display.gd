## A component to handle displays.
#@tool
class_name Display
extends Device

@onready var content_no_connection = preload("res://addons/liblast_framework/device/display/no_connection.tscn")
@onready var content_missing_content = preload("res://addons/liblast_framework/device/display/missing_content.tscn")

var resolution: Vector2i = Vector2i(720,360)

var content:
	set = _set_content


var video_signal: SubViewport:
	set = _set_video_signal

var _viewport_texture: ViewportTexture

#@export var refresh_rate_hz : int = 30:
	#set(value):
		#refresh_rate_hz = value
		#_setup_vblank_timer()

#var _vblank_timer : Tween

#var _last_redraw_at_msec : int = 0


func _set_content(value):
	#if value == content:
		#return false

	# remove old content

	for child in %Content.get_children():
		child.queue_free()
	
	await get_tree().process_frame

	if value is not PackedScene:
		content = content_missing_content

	content = value
	
	if content is PackedScene:
		%Content.add_child(content.instantiate())
	%Content.show()
	%Content.process_mode = Node.PROCESS_MODE_PAUSABLE
	
	await get_tree().process_frame
	
	_viewport_texture.viewport_path = $SubViewport.get_path()
	$Mesh.mesh.material.set_shader_parameter("texture_emission", _viewport_texture)

	var new_texture = ViewportTexture.new()
	new_texture.viewport_path = $SubViewport.get_path()

	$Mesh.mesh.material.set_shader_parameter("texture_emission", new_texture)


func _set_video_signal(value: SubViewport):
	# no change
	if value == video_signal:
		return false
	
	if not value is SubViewport:
		%Content.show()
		%Content.process_mode = Node.PROCESS_MODE_PAUSABLE
		return
	
	%Content.hide()
	%Content.process_mode = Node.PROCESS_MODE_DISABLED

	# deactivate disconnected viewport (to save on processing)
	if video_signal is SubViewport:
		video_signal.process_mode = Node.PROCESS_MODE_DISABLED

	# activate newly assigned viewport
	video_signal = value
	video_signal.process_mode = Node.PROCESS_MODE_PAUSABLE

	_viewport_texture.viewport_path = video_signal.get_path()

	$Mesh.mesh.material.set_shader_parameter("texture_emission", _viewport_texture)

#
#func _redraw_display(frame_index) -> void:
	#if is_instance_valid(video_signal):
		#video_signal.render_target_update_mode = SubViewport.UPDATE_ONCE
		#Log.log("Display: %d frame drawn after %d ms" % [frame_index, Time.get_ticks_msec() - _last_redraw_at_msec])
	#else:
		#push_error("Display: frame %d failed to redraw after %d ms" % [frame_index, Time.get_ticks_msec() - _last_redraw_at_msec])
#
	#_last_redraw_at_msec = Time.get_ticks_msec()


#func _setup_vblank_timer() -> void:
	#if _vblank_timer is Tween:
		#if _vblank_timer.is_playing:
			#_vblank_timer.kill()
	#_vblank_timer = create_tween().set_loops(0)
	#_vblank_timer.loop_finished.connect(_redraw_display)
	#_vblank_timer.tween_interval(1.0 / refresh_rate_hz)
	#_vblank_timer.play()


func _ready() -> void:
	_viewport_texture = $Mesh.mesh.material.get_shader_parameter("texture_emission")

	video_signal = get_node_or_null(_viewport_texture.viewport_path)

	#_setup_vblank_timer()

	#content = content_no_connection

	if connection is Computer:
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
