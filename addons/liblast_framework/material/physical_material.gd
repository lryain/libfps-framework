## Liblast Framework's resource that defines how a material interacts with
## various systems. For example footstep, jump, collision and friction sounds.
## Bullet hole decals, impact sounds and particle effects
extends Resource
class_name PhysicalMaterial

@export var material_name : String

@export_category("Audio")

@export var audio_footstep: AudioStream ## biped footfall (hard boots)
@export var audio_land: AudioStream ## biped landing from a jump (hard boots)
@export var audio_jump: AudioStream ## biped jumping off (hard boots)
@export var audio_bump: AudioStream ## slow/soft impact with a larger object, no damage sustained. Example: biped bumps into crate
@export var audio_hit_fast: AudioStream ## high velocity impact with smaller object - bullet, blade or tool
@export var audio_hit_slow: AudioStream ## low velocity impact with a slower object - crowbar, hammer, rock, BB from a slingshot
@export var audio_smash: AudioStream ## fast impact with a larger object - a crate, barrel, body
@export var audio_friction: AudioStream ## pushing along another surface - example: biped pushing crate or barrel

@export_category("Decals") ## Visual marks left after various interactions with (mostly) weapons, projectiles or explosives

## 1~3 cm diameter, shallow to zero penetration.
## Examples: subsonic hollowpoint / slug / ball projectiles from firearms
## Examples: heavy pointed hammer, arrow from a bow
@export var decal_bullet_hit: PackedScene

## 1~3 cm diameter, medium to deep penetration.
## Examples: supersonic small bullets, subsonic armor-piercing ones
## Examples: steel-tipped crossbow bolt
@export var decal_bullet_hole: PackedScene

## ~1 cm width, 3~5 cm length cut mark from a sharp weapon or tool - possible penetration (depending on material hardness)
## Examples: knife, dagger, sword, circular saw blade,
@export var decal_cut: PackedScene

## ~3 cm width, 4~6 cm length hit mark from a blunt weapon or tool - no penetration.
## Examples: rock, BB from a slingshot or airgun, hammer
@export var decal_dent: PackedScene

## ~10-15 cm diameter burn mark from flame, small explosive or energy projectile/beam
## Examples: laser beam, plasma bolt, incendiary bullet, drop of napalm
@export var decal_burn : PackedScene

## 30-80 cm diameter scorch from large explosion, flame or energy discharge
## Examples: grenade, rocket, plasma blast, napalm ball
@export var decal_scorch : PackedScene

@export_category("VFX") ## Particle effects left after impacts from projectiles or weapons

## High velocity impact from a small (<2 cm diameter) projectile, weapon or energy beam (examples: bullet, spinningsaw blade, laser beam)
## This should produce a lot of small particles going quite far perpendicular to the impact normal + smoke and sparks if applicable
@export var vfx_hit_high_velocity : PackedScene

## low velocity impact from a small (<2 cm in diameter) projectile, weapon or tool (examples: rock, BB from a sling, crowbar, hammer)
## This should produce a few larger particles and possily a little smoke
@export var vfx_hit_low_velocity : PackedScene
