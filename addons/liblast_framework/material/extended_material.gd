@tool
class_name ExtendedMaterial
extends ShaderMaterial

@export var physical_material : PhysicalMaterial

#@export var physical_material_type := PysicalMaterialType.DEFAULT

@export var physics_material : PhysicsMaterial

func _init() -> void:
	shader = preload("res://addons/liblast_framework/data/shaders/ubershader.gdshader")
