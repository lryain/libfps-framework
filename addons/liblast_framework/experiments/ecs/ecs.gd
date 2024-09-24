extends Node
class_name ProjectileECS

@export var world_node: Node3D

@onready var world = world_node.get_world_3d()
@onready var scenario = world.scenario
@onready var space = world.space

var projectiles : Array[RID]


class Projectile extends RefCounted:
	var instance : RID
	
	var position : Vector3
	var rotation : Vector3
	var velocity : Vector3
	
	var mesh : ArrayMesh
	
	func _init():
		mesh.get_rid()
		instance = RenderingServer.instance_create()
		#RenderingServer.instance_set_base(instance)
	func shoot_projectile():
		pass
