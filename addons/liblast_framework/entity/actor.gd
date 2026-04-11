## Actor is an active or antonomous entity capable of recieving control events
## and exerting influence on the world. Actor is meant as a parent class
## to characters, monsters, vehicles etc.

@abstract class_name Actor
extends Entity

## Actuators & Sensors are ways to steer and monitor Actors. Terminology comes from robotics
## And Blender Game Engine (RIP). The terms are unique and so searchable in the codebase.
## "Controls" would be confusing with nodes. Input and Output isn't really descriptive enough,
## As it would require to know from what perspective we're talking. Actuiators and Sensors
## Describe the direction of data flow between "brain" and "body"  (- unfa, 2026-01-18)
#var actuators: Array [Actuator] ## Commands sent from ActorController to Actor
#var sensors: Array [Sensor] ## Feedback from Actor to Actor COntroller

var controller: ActorController
var spectators: Array[ActorController]

# INLINE CLASSES

## special attribute - feedback from the actor's body to it's brain
class Sensor extends Actor.Attribute:
	pass
	#var is_actor_output : bool = true

## special attribute - commands from actor's brain to it's body
class Actuator extends Actor.Attribute:
	pass
	#var is_actor_input : bool = true


class State extends Entity.State:
	func add_actuator(attribute_id: String, linked_property: NodePath, type: Actor.Actuator.Type):
		var actuator = Actor.Actuator.new(self.instance, attribute_id, linked_property, type)
		attributes.append(actuator)
		#instance.actuators.append(actuator)


	func add_sensor(attribute_id: String, linked_property: NodePath, type: Actor.Sensor.Type):
		var sensor = Actor.Sensor.new(self.instance, attribute_id, linked_property, type)
		attributes.append(sensor)
		#instance.attributes.append(sensor)


## Initiate Actor's state, actuators and sensors. Virtual method, must be overriden by descendant classes
@abstract func _init_state(state);

## Override Entity's function
func _ready() -> void:
	#host = get_parent()
	# wait until the entity is enlisted in Game
	var tries = 10
	while id == -1:
		tries -= 1
		await get_tree().process_frame
		if tries == 0:
			push_error("Actor %s never got assigned an Entity ID!" % name)
			return
	state = Actor.State.new(self)
	state = _init_state(state)
	var success = _verify_state(state)
	assert(success, "Entity ID %d \"%s\" state verification failed" % [id, name])
	ready.emit()


## Attaches an ActorCoontroller to this Actor
func attach_controller(new_controller: ActorController) -> bool:
	if is_instance_valid(controller):
		push_error("Actor ID %d \"%s\" failed to attach controller ID %d \"\". Another controller ID %d \"%s\" is already connected!" % [id, name, new_controller.id, new_controller.name, controller.id, controller.name])
		return false
	else:
		controller = new_controller
		Log.log("Actor ID %d \"%s\" attached controller ID %d \"%s\"" % [id, name, controller.id, controller.name])
		return true


## Write value to a given actuator
#func actuate(actuator_id: int, value: Variant) -> void:
	#assert(actuators.size() >= actuator_id, "Actor %s tried to use non-existent actuator_id %d!" % [name, actuator_id])
	#actuators[actuator_id].value = value


## Read value from a given sensor
#func sense(sensor_id: int) -> Variant:
	#assert(sensors.size() >= sensor_id, "Actor %s tried to use non-existent sensor_id %d!" % [name, sensor_id])
	#return sensors[sensor_id].value
