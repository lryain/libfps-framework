@tool
extends Device
class_name LED


@export var color : Color : set = set_color
var material = StandardMaterial3D.new()
var timer = Timer.new()
var is_powered_on = false

func _ready():
	add_child(timer)
	timer.timeout.connect(flash)
	timer.wait_time = 0.1
	
	if connection is Computer:
		connection as Computer
		connection.powered_on.connect(power_on)
		connection.powered_off.connect(power_off)

func power_on():
	is_powered_on = true
	timer.start()

func power_off():
	is_powered_on = false
	timer.stop()
	set_color(Color.RED)

func flash():
	if is_powered_on:
		set_color(Color.GREEN if color != Color.GREEN else Color(0, 0.8, 0))

func set_color(new_color : Color):
	color = new_color
	get("mesh").material.albedo_color = new_color
	material.albedo_color = new_color
