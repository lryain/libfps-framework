@tool
class_name MeshComponent
extends MeshInstance3D

@export var randomize_world_noise_uvw_offset : bool = false
#@export var randomize_base_color : bool = false

var rng : RandomNumberGenerator

func _ready() -> void:
	rng = RandomNumberGenerator.new()
	if randomize_world_noise_uvw_offset:
		rng.seed = hash(global_position)
		var offset = Vector3.FORWARD.rotated(Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf()) * rng.randf()
		set_instance_shader_parameter(&"texture_world_noise_uvw_offset", offset)


func get_physical_material() -> PhysicalMaterial:
	var mat = get_active_material(0)
	if mat is ExtendedMaterial:
		return mat.physical_material
	else:
		return PhysicalMaterial.new()
