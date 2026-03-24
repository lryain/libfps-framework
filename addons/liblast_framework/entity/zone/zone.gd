## Zone designates part of the game world to keep track of bodies within and process components on them
## Zone is an area in which Sensor can measure things.
class_name Zone
extends Entity
@onready var debug_indicator : DebugIndicator = get_node_or_null("DebugIndicator")

@export var affects_characters_only : bool = true

var bodies_count : int = 0:
	set(value):
		bodies_count = value

		if not debug_indicator:
			return
		debug_indicator.label_text = "Zone bodies: %d" % [bodies_count]
		if value > 0:

			debug_indicator.dot_color = Color.GREEN
		else:
			debug_indicator.dot_color = Color.RED

var bodies : Array[PhysicsBody3D]


func _init_state(state):
	state.add_attribute("bct", ^":bodies_count", Entity.Attribute.Type.INTEGER)
	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass


func _on_body_entered(body: PhysicsBody3D):
	if affects_characters_only and body.get_child(0) is not Character:
		return
	bodies.append(body)
	bodies_count += 1


func _on_body_exited(body: PhysicsBody3D):
	if affects_characters_only and body.get_child(0) is not Character:
		return
	if bodies.has(body):
		bodies.erase(body)
		bodies_count -= 1
	else:
		push_error("Body %s left a Zone %s but has never entered it?" % [str(body), str(self)])


func _init():
	var node = self
	if node is Area3D:
		node.body_entered.connect(_on_body_entered)
		node.body_exited.connect(_on_body_exited)
