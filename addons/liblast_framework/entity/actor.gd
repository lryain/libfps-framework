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
var actuators: Array [Actuator] ## Commands sent from ActorController to Actor
var sensors: Array [Sensor] ## Feedback from Actor to Actor COntroller

var controller: ActorController
var spectators: Array[ActorController]

# INLINE CLASSES

## special attribute - feedback from the actor's body to it's brain
class Sensor extends Entity.Attribute:
	pass
	#var is_actor_output : bool = true

## special attribute - commands from actor's brain to it's body
class Actuator extends Entity.Attribute:
	pass
	#var is_actor_input : bool = true


class State extends Entity.State:
	func add_actuator(attribute_id : String, linked_property : NodePath, type : Entity.Attribute.Type):
		attributes.append(
			Entity.Attribute.new(self.entity, attribute_id, linked_property, type)
			)

	func add_sensor(attribute_id : String, linked_property : NodePath, type : Entity.Attribute.Type):
		attributes.append(
			Entity.Attribute.new(self.entity, attribute_id, linked_property, type)
			)

## Initiate actor's stte, actuators nad sensors. Virtual method, must be overriden by descentant classes
@abstract func _init_state(state);


func attach_controller(new_controller: ActorController) -> bool:
	if is_instance_valid(controller):
		push_error("Actor ID %d \"%s\" failed to attach controller ID %d \"\". Another controller ID %d \"%s\" is already connected!" % [id, name, new_controller.id, new_controller.name, controller.id, controller.name])
		return false
	else:
		controller = new_controller
		Log.log("Actor ID %d \"%s\" attached controller ID %d \"\"" % [id, name, controller.id, controller.name])
		return true
