extends Control


var rotate_world = false
var rotation_speed = 0.01

##TODO change with animation lol
func _process(delta):
	if rotate_world:
		%World.rotation.y += rotation_speed
##TODO what the feck.
@export var anim = $HBoxContainer/Control/CenterContainer/ModelView/SubViewport/World/bot01/AnimationPlayer
@export var body_mesh = $HBoxContainer/Control/CenterContainer/ModelView/SubViewport/World/bot01/bot_01/Skeleton3D/Body
@onready var color_picker_scene = preload("res://addons/liblast_framework/gui/character_setup/color_picker.tscn")
var body_material: ExtendedMaterial


func _ready():
	for animation in anim.get_animation_list():
		%AnimationOption.add_item(animation)

	%AnimationOption.item_selected.connect(animate)
	#%AnimationOption.select(%AnimationOption.item_count-1)

	body_material = body_mesh.mesh.surface_get_material(0)
	Log.log(["CharacterSetupMenu found character body material: ", body_material])
	var customizable_color_count = body_material.get(&"shader_parameter/udim_variants_active")
	Log.log(["CharacterSetupMenu found customizable color parameters: ", customizable_color_count], Log.Type.INFO)
	for customizable_color_index in range(1, customizable_color_count + 1):
		var color_picker = color_picker_scene.instantiate()
		color_picker.text = "COLOR %d " % customizable_color_index
		color_picker.color = body_material.get(StringName("shader_parameter/udim_variant_%d_base_color_override" % customizable_color_index))
		color_picker.connect("color_changed", _set_customizable_color.bind(customizable_color_index))
		%Colors.add_child(color_picker)


func _get_customizable_color(customizable_color_index: int) -> Color:
	# first get the material's base color for specific variant
	var default_color = body_material.get(StringName("shader_parameter/udim_variant_%d_base_color_override" % customizable_color_index))
	# then try to get per-instance customized color
	var custom_color = body_mesh.get(StringName("instance_shader_parameters/instance_udim_variant_%d_base_color_override" % customizable_color_index))
	if custom_color.a > 0:
		return custom_color
	else:
		return default_color


func _set_customizable_color(new_color: Color, customizable_color_index: int):
	body_mesh.set(StringName("instance_shader_parameter/instance_udim_variant_%d_base_color_override" % customizable_color_index), new_color)


#func change_material_albedo(new_color, body_material):
	#var mat = body_mesh.mesh.surface_get_material(body_material)
	#mat.albedo_color = new_color


func animate(selected):
	anim.play(%AnimationOption.get_item_text(selected))


func _on_rotating_toggled(toggled_on):
	if toggled_on:
		rotate_world = true
	else:
		rotate_world = false
		%World.rotation = Vector3.ZERO


func _on_rotating_value_changed(value):
	rotation_speed = value


func _on_camera_item_selected(selected):
	if selected == 0:
		%Full.current = true
	if selected == 1:
		%Head.current = true


func _on_animate_toggled(toggled_on):
	pass # Replace with function body.

func _on_color_changed(body_material, new_color):
	var material = body_mesh.mesh.surface_get_material(body_material)
	material.albedo_color = new_color
	body_mesh.mesh.surface_set_material(body_material, material)
