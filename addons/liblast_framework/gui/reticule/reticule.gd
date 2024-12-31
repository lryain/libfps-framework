@tool
class_name Reticule
extends CenterContainer

## Storage for ReticuleElement. Saving this to .tres will save the entire crosshair.
@export var profile : ReticuleProfile # : set = on_profile_change

#func on_profile_change(new_profile):
	#profile = new_profile
	#for element in profile.elements:
		#element.changed.connect(on_element_changed.bind(element))
		#
#func on_element_changed(value):
	#print(value)

## this will hold the screens centre position when added to `self`
var center = Control.new()

## A canvas layer for each ReticuleElement
var sprites : Array[Sprite2D]

@export var sharp_mode : bool = true
@export var antialias : bool = true
@export var reticule_size : float = 128.0
@export var reticule_scale : float = 1.0


@export var generate = false : set = draw_reticule_elements
func draw_reticule_elements(activate):
	activate = false
	
	if get_node_or_null("Center"):
		for child in get_node("Center").get_children(): child.queue_free()
		pass
	else:
		center = Control.new()
		add_child(center)
		center.name = "Center"
		center.owner = self
		
	for element in profile.elements:
		var sprite = Sprite2D.new()
		#
		var svg = SVG.new()
		
		if element.title.is_empty():
			pass
		else:
			sprite.name = element.title
		
		
		#center the svg drawing.
		svg.root.height = reticule_size
		svg.root.width = reticule_size
		
		svg.root.viewbox_height = reticule_size
		svg.root.viewbox_width = reticule_size
		
		for child in svg.root.children:
			print(child)
			child.rotation = element.rotation
			child.rotation_origin_x = reticule_size/2
			child.rotation_origin_y = reticule_size/2
		
		svg.root.viewbox_min_x = float(-reticule_size/2) - (0.5 if sharp_mode else 0)
		svg.root.viewbox_min_y = float(-reticule_size/2) - (0.5 if sharp_mode else 0)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if antialias else CanvasItem.TEXTURE_FILTER_NEAREST
		
		svg.root.children.append(element.to_svg())
		
		center.add_child(sprite)
		sprite.owner = self
		#sprite.scale = Vector2(1.0/reticule_scale, 1.0/reticule_scale)
		sprite.texture = SVG.get_texture(SVG.create_tag(svg.root), reticule_scale)

		print(SVG.create_tag(svg.root))
	
