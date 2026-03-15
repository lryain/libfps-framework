extends ActorController

var last_input_time_msec: int = -1

func _init_state(state: Entity.State) -> Entity.State:
	state = super(state)
	if not Game.is_entity(host):
		push_error("ActorController ID %d \"%s\" has invalid host attached" % [id, name])
		return
	# attach this Controller to host Actor!
	var result = host.attach_controller(self)
	if not result:
		push_error("ActorController ID %d \"%s\" failed to attach to host ID %d \"%s\"" % [id, name, host.id, host.name])

	state.add_attribute("lit", ^":last_input_time_msec", Entity.Attribute.Type.INTEGER)

	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass


func _unhandled_input(event: InputEvent) -> void:
	last_input_time_msec = Game.shared_time.server_time_msec
	Log.log("Jump!", Log.Type.SUCCESS)
	Game.get_entity_id(host).actuators[0].value = true
	#if event is InputEventAction:
		#match event.action:
			#&"move_jump":
