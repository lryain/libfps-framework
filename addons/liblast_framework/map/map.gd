## The container object for the map.
extends Node3D
class_name Map

@export var content_uuid = UUID.new().to_string()
@export var metadata : ContentMetadata

#func _ready():
	#metadata.map_hash = hash(self)
  
