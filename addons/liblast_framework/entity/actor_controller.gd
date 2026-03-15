## ActorController is a controller for Actors. An Actor can have a designate ActorBrain,
## which will then receive sensoir data and be able to trigger actuatorsof the actor.
## Basic ActorBrain examples are HumanBrain and BotBrain.
## HumanController comes with a HUD and uses physical system inputs to control bound actor
## BotController takes in sensor data and generates actuator events to simulate a human player
## Other ActorController types could be MonsterController, HordeController, RobotController - classes
## meant to be used in single player experiences, similar to BotController but with simplified
## AI logic, that are mean to present patternized behaviours pthat players cna learn to "dance"
## with the enemies and get into a satisfying combat rhythm with them (for example like in Quake 2)

@abstract class_name ActorController
extends Entity

var attached_actor_id: int:
	set = _set_attached_actor_id
var attached_actor: Actor
var input_active: bool


func _unhandled_input(event: InputEvent) -> void:
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _set_attached_actor_id(value: int):
	attached_actor_id = value
	assert(Game._entities_by_id.has(attached_actor_id), "ActorController tried attachign to Actor ID %d but it's not there!")
	attached_actor = Game._entities_by_id[attached_actor_id]


func _init_state(state: Entity.State) -> Entity.State:
	state.add_attribute("aid", ^":attached_actor_id", Entity.Attribute.Type.INTEGER)
	state.add_attribute("iac", ^":input_active", Entity.Attribute.Type.BOOL)
	return state


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass
