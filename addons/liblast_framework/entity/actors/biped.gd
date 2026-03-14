## Parent class for all humanoidal actors
class_name Biped
extends Actor


func _init_state(state):
	## ATTRIBUTES
	# motion
	state.add_attribute("pos", ^"..:position", Entity.Attribute.Type.VECTOR3) # ..: accesses position on parent entity
	#state.add_attribute("rot", "../rotation", Entity.Attribute.Type.QUATERNION)
	state.add_attribute("aim", ^":aim", Entity.Attribute.Type.VECTOR2)
	state.add_attribute("vel", ^"..:velocity", Entity.Attribute.Type.VECTOR3)
	#state.add_attribute("avl", "../angular_velocity", Entity.Attribute.Type.VECTOR3)
	# integrity
	state.add_attribute("hpc", ^":hit_points_core", Entity.Attribute.Type.INTEGER)
	state.add_attribute("hpa", ^":hit_points_armor", Entity.Attribute.Type.INTEGER)
	state.add_attribute("alv", ^":alive", Entity.Attribute.Type.BOOL)
	state.add_attribute("inv", ^":invulnerable", Entity.Attribute.Type.BOOL) # damage and pushback is nullified
	state.add_attribute("eth", ^":ethereal", Entity.Attribute.Type.BOOL) # noclip mode

	## ACTUATORS
	# locomotion
	state.add_attribute("mwd", ^":wish_direction", Actor.Actuator.Type.VECTOR3)
	state.add_attribute("mjp", ^":move_jump", Actor.Actuator.Type.BOOL)
	state.add_attribute("mcr", ^":move_crouch", Actor.Actuator.Type.BOOL)
	state.add_attribute("msk", ^":move_sneak", Actor.Actuator.Type.BOOL)
	# weapons
	state.add_attribute("wt1", ^":weapon_trigger_primary", Actor.Actuator.Type.BOOL)
	state.add_attribute("wt2", ^":weapon_trigger_secondary", Actor.Actuator.Type.BOOL)
	state.add_attribute("wrl", ^":weapon_reload", Actor.Actuator.Type.BOOL)
	state.add_attribute("wsl", ^":weapon_select", Actor.Actuator.Type.INTEGER)
	state.add_attribute("wdp", ^":weapon_drop", Actor.Actuator.Type.BOOL)

	## SENSORS
	# weapon feedback (damage dealt)
	state.add_attribute("tht", ^":target_hit", Actor.Sensor.Type.BOOL)
	state.add_attribute("tdd", ^":target_destroyed", Actor.Sensor.Type.BOOL)
	state.add_attribute("tid", ^":target_entity_id", Actor.Sensor.Type.INTEGER)
	# damage taken
	state.add_attribute("dta", ^":damage_taken_amount", Actor.Sensor.Type.INTEGER) ## actor was hit
	state.add_attribute("dtp", ^":damage_taken_source", Actor.Sensor.Type.INTEGER) ## attacker entity ID (used for damage compass or Bot revenge etc)
	state.add_attribute("dtp", ^":damage_taken_position", Actor.Sensor.Type.VECTOR3) ## global position of damage source (used for damage compass)
	state.add_attribute("dtt", ^":damage_taken_type", Actor.Sensor.Type.INTEGER) ## type of damage recieved (fall, hazard, projectile, hitscan, blast, meele)
	state.add_attribute("dtf", ^":damage_taken_fatal", Actor.Sensor.Type.BOOL) ## actor destroyed

	# locomotive system
	state.add_attribute("lbf", ^":locomotion_blocked_forward", Actor.Sensor.Type.BOOL) ## can't move forward
	state.add_attribute("lbf", ^":locomotion_blocked_above", Actor.Sensor.Type.BOOL) ## can't jump or stand up
	state.add_attribute("lmt", ^":locomotion_medium_type", Actor.Sensor.Type.INTEGER) ## current locomotion medium (AIR, GROUND, WATER, ZERO-G etc.)

	return state


func _ready():
	super()
	if not is_node_ready():
		await ready
	assert(host is CharacterBody3D, "Biped must be used as a child of CharacterBody3D, not %s. Check if host is properly set in Biped \"%s\"" % [var_to_str(host), self.name])


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass
