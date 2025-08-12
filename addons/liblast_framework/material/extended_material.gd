@tool
class_name ExtendedMaterial
extends ShaderMaterial

enum PysicalMaterialType {DEFAULT, CONCRETE, METAL, GLASS, ELECTRIC, ROCK, WATER, WOOD, DISPLAY}

@export var physical_material_type := PysicalMaterialType.DEFAULT

@export var physics_material : PhysicsMaterial

func _init() -> void:
	shader = preload("res://addons/liblast_framework/data/shaders/ubershader.gdshader")
