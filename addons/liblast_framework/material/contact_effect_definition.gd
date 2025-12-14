## Gathers together information describing what should happen when
## a specific type of surface gets in contact with a specific kind of projectile
## weapon, tool or other entity (for example a rigid body prop)
## Contact between different pairs of entities can involve a combination
## of various effects ranging from trivial to exotic.

## 1. Sound effect played at contact point (example: biped footfall on a glass floor)
## 2. Particle effect rendered at contact point (example: bullet hitting a brick wall)
## 3. Flash of colored light spawned at contact point (example: rocket hitting a wooden wall)
## 4. Semi-permanent decal entity placed upon one of the interacting objects (example: bucket of paint hitting a character)
## 5. Damage dealt to vulnerable entities (example: hammer falling on a wooden chest)
## 6. Push force applied to vulnerable entities (example: shotgun slug hitting a bowling ball)
## 7. Activation of special trigger entities (example: brick resting on a pressure plate)
## 8. Special effects (buffs, de-buffs) applied to specific entities (example: fireball hitting a haystack)


## Examples of concact pair configurations:
## Subsonic 9mm hollowpoint bullet hitting a 0.2 mm steel plate.
## Rocket-propelled grenade hitting a lake.
## Blade of a sword cutting a sandbag
## Empty steel oil drum falling onto a concrete slab
## Birdshot hitting a party balloon
## A plate of apple pie hitting a brick wall

class_name ContactEffectDefinition
extends Resource
var particles: GPUParticles3D
var smoke: GPUParticles3D
var decal: Decal
var sound: AudioStreamPlayer3D
var damage: float ## how much damage to deal to target
var damage_type : StringName ## special type of damage might be affected by target's resistances and vulnerabilities
var pushback_force: float ## how much velocity to impart on target
var trigger_group: StringName ## contact activates trigger entities in matching trigger groups
