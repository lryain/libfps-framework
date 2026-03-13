class_name TriggerComponent
extends EntityComponent

@onready var debug_indicator: DebugIndicator = get_node_or_null("DebugIndicator")

@export var active : bool = false:
	set(value):
		active = value
		#print("Trigger state ", active)
		if targets.is_empty():
			push_warning("TriggerComponent ID %d (on entity ID %d \"%s\"): no targets specified!" % [id, host.id, host.name])
			return

		for i in targets:
			if is_instance_valid(i):
				i.set(&"active", active)
			else:
				push_error("TriggerComponent ID %d (on entity ID %d \"%s\"): has invalid targets %s!" % [id, host.id, host.name, str(targets)])

		if not debug_indicator:
			return
		debug_indicator.label_text = "Trigger active: %s" % str(active)
		if active:
			debug_indicator.dot_color = Color.GREEN
		else:
			debug_indicator.dot_color = Color.RED


@export var targets : Array[Node3D]
func activate(_body):
	if active:
		return

	if host.bodies_count > 0:
		active = true


func deactivate(_body):
	if host.bodies_count == 0:
		if active:
			active = false


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass

func _process_tick(delta : float, tick : int, tick_msec: int):
	pass


func _init_state(state: Entity.State):
	state.add_attribute("acv", "active", Entity.Attribute.Type.BOOL)
	if debug_indicator:
		debug_indicator.global_position = get_parent().global_position + Vector3.DOWN * 1.0
		debug_indicator.label_text = "Trigger"

	host = host as Zone
	if not host:
		push_error("TriggerComponent: missing host Zone Entity")
		return

	host.body_entered.connect(activate)
	host.body_exited.connect(deactivate)

	return state
