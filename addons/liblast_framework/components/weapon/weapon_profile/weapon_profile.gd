extends Resource
class_name WeaponProfile


## UNDER CONSTRUCTION!!!!!!!!!!!!


# Weapon Identity
@export_group("Identity")
@export var name: String
@export var manufacturer: Corporation
@export var model_code: String
#@export var mesh: ArrayMesh
@export var scene: PackedScene
@export_subgroup("Sounds")
@export var sound_fire: AudioStream
@export var sound_reload: AudioStream
@export var sound_charge: AudioStream
@export var sound_empty: AudioStream


## Weapon Stats
@export_group("Stats")
@export_subgroup("Projectile")
@export var projectile_per_shot: int = 1
@export var ammo_per_shot: int = 1
@export var rate_of_fire: float = 1.0
@export var reload_time: float = 2.5
@export var damage: float = 10.0
@export var range: float = 1000.0
@export var projectile_speed: float = 100.0
@export var explosion_radius: float = 0.0
@export var recoil: float = 0.1
@export_subgroup("Magazine")
@export var capacity: int = 30
@export var total_ammo_capacity: int = 120

@export_subgroup("Explosive")
@export_enum("Area", "Raycasts") var explosion_type : int

@export_subgroup("Thrown")
@export var thrown: bool = false
@export var arc: bool = false
@export var lob: bool = false
@export var charge_throw: bool = false


@export_group("Flags")
@export var iron_sight: bool = false
@export var complex_projectile: bool = false  
@export var dual_wielding: bool = false     
@export var silenced: bool = false            
@export var uses_energy: bool = false         
@export var uses_hitscan: bool = false         
@export var charge_time: float = 0.0      
@export var has_scope: bool = false
