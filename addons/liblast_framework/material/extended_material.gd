class_name ExtendedMaterial
extends ShaderMaterial

enum LFPysicalMaterialType {DEFAULT, CONCRETE, METAL, GLASS, ELECTRIC, ROCK, WATER, WOOD, DISPLAY}

@export var physical_material_type := LFPysicalMaterialType.DEFAULT

@export var physics_material : PhysicsMaterial
