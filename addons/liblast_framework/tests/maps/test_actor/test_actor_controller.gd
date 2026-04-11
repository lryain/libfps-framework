extends ActorController

var last_input_time_msec: int = -1

func _init_state(state: Entity.State) -> Entity.State:
	# inherit
	state = super(state)
	
	if not Game.get_entity(host):
		push_error("ActorController ID %d \"%s\" has invalid host attached" % [id, name])
		return
	# attach this Controller to host Actor!
	var result = Game.get_entity(host).attach_controller(self)
	if not result:
		push_error("ActorController ID %d \"%s\" failed to attach to host ID %d \"%s\"" % [id, name, Game.get_entity(host).id, Game.get_entity(host).name])

	state.add_attribute("lit", ^":last_input_time_msec", Entity.Attribute.Type.INTEGER)

	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
	%IsOnFloorIndicator.button_pressed = Game.get_entity(host).is_on_floor


#func _unhandled_input(event: InputEvent) -> void:
	#last_input_time_msec = Game.shared_time.server_time_msec
	#Log.log("Actuate!", Log.Type.SUCCESS)
	#if event is InputEventAction:
		#match event.action:
			#&"move_jump":


func _on_jump_trigger_pressed() -> void:
	Game.get_entity(host).jump = true
