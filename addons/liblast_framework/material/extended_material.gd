@tool
## Libast Framework's material resource that defines not just apearance
## but also physics, audio, impact response. Usa cases: concrete-type material
## that defines footsteps, bullet hit decals, sounds and particle effects,
## friction etc.

class_name ExtendedMaterial
extends ShaderMaterial

@export var physical_material : PhysicalMaterial

#@export var physical_material_type := PysicalMaterialType.DEFAULT

@export var physics_material : PhysicsMaterial

func _init() -> void:
	if not shader:
		shader = preload("uid://bs0q5b4wiy0ar") # ubershader.gshader
	if not get_shader_parameter(&"texture_distress_masks"):
		set_shader_parameter(&"texture_distress_masks", preload("uid://ct16kgdupg0aw")) # distress_masks_01.png
