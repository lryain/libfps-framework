extends Resource
class_name PhysicalMaterial

@export var material_name : String

@export_category("Audio")

@export var audio_footstep : AudioStream
@export var audio_land : AudioStream
@export var audio_jump : AudioStream
@export var audio_bump : AudioStream
@export var audio_hit : AudioStream
@export var audio_smash : AudioStream

@export_category("Decals")

@export var decal_bullet_hit : PackedScene
@export var decal_hit : PackedScene

@export_category("VFX")

@export var vfx_bullet_hit : PackedScene

@export var vfx_hit : PackedScene
