class_name SVG
extends Resource

## Example usage:
	#var icon = SVG.new()
	#icon.root.width = 24
	#icon.root.height = 24
	#var rect = SVG.Rect.new()
	#rect.rx = 4
	#rect.ry = 4
	#rect.width = 24
	#rect.height = 24
	#rect.fill = lexicon.colors.get(color)
	#button.connect("pressed", add_from_button.bind(str(color)))
	#button.tooltip_text = color
	#icon.root.children.append(rect)
	#var svg = SVG.create_tag(icon.root)
	#button.icon = SVG.get_texture(svg)

const start_tag = '<'
const end_tag = '>'
const limiter = '/'
const hyperlink = 'xmlns="http://www.w3.org/2000/svg"'
const new_line = '\n'
var xml = ""
var root = Root.new()
var def = Define.new()

static func get_texture(xml : String, scale=1.0):
	var image = Image.new()
	var texture = ImageTexture.new()
	image.load_svg_from_string(xml, scale)
	return ImageTexture.create_from_image(image)

static func add_to_parent(element : Parent, tag : Tag):
	element.children.append(tag)

static func create_tag(element : Tag):
	var tag_str : String = start_tag + element.name

	if element is Root:
		tag_str += ' width="%d" height="%d" %s viewBox="%.2f %.2f %d %d"' % [
			element.width, element.height, hyperlink,
			element.viewbox_min_x, element.viewbox_min_y,
			element.viewbox_width, element.viewbox_height
		]
		
		if element.rotation != 0:
			tag_str += ' transform="rotate(%.2f %.2f %.2f)"' % [element.rotation, element.rotation_origin_x, element.rotation_origin_y]
	
	elif element is Group:
		tag_str += ' id="%s"' % element.id
	elif element is Use:
		tag_str += ' href="#%s" x="%.2f" y="%.2f"' % [element.href, element.x, element.y]
	elif element is Shape:
		# Handle fill

		tag_str += ' fill="%s"' % ["#" + element.fill.to_html(false)]
		
		# Handle fill opacity
		if element.fill.a != 1.0:
			tag_str += ' fill-opacity="%.2f"' % element.fill.a
		
		# Handle stroke
		tag_str += ' stroke="%s"' % ["#" + element.stroke.to_html(false)]
		
		# Handle stroke opacity
		if element.stroke.a != 1.0:
			tag_str += ' stroke-opacity="%.2f"' % element.stroke.a
		
		# Handle stroke width
		tag_str += ' stroke-width="%.2f"' % element.stroke_width
		
		
		if element.stroke_dasharray.is_empty():
			pass
		else:
			tag_str += ' stroke-dasharray="%s"' % element.stroke_dasharray
		
		# Handle stroke dash offset
		if element.stroke_dashoffset != 0.0:
			tag_str += ' stroke-dashoffset="%.2f"' % element.stroke_dashoffset
		
		# Add shape-specific attributes
		if element is Rect:
			tag_str += ' x="%.2f" y="%.2f" width="%.2f" height="%.2f" rx="%.2f" ry="%.2f"' % [
				element.x, element.y, element.width, element.height, element.rx, element.ry
			]
		elif element is Circle:
			tag_str += ' cx="%.2f" cy="%.2f" r="%.2f"' % [element.cx, element.cy, element.r]
		elif element is Line:
			tag_str += ' x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f"' % [
				element.x1, element.y1, element.x2, element.y2
			]
	
	if element is Polygon:
		tag_str += ' points="'
		for point in element.points:
			tag_str += "%.2f,%.2f " % [point.x, point.y]
		
		tag_str += '"'

			
			
	if element is Parent:
		tag_str += end_tag + new_line
		for child in element.children:
			tag_str += create_tag(child)
		tag_str += start_tag + limiter + element.name + end_tag + new_line
	else:
		tag_str += limiter + end_tag + new_line
	return tag_str

class Tag:
	pass

class Parent extends Tag:
	var children : Array[Tag]

class Root extends Parent:
	const name = 'svg'
	var width : int
	var height : int
	
	var viewbox_width : int
	var viewbox_height : int
	var viewbox_min_x : float
	var viewbox_min_y : float
	
	var rotation : float
	var rotation_origin_x : float
	var rotation_origin_y : float
	
class Define extends Parent:
	const name = 'def'

class Group extends Parent:
	const name = 'g'
	var id : String

class Use extends Tag:
	const name = 'use'
	var href : String
	var x : int
	var y : int

class Shape extends Tag:
	var fill : Color
	var fill_opacity : float = 1.0 
	var stroke : Color
	var stroke_opacity : float = 1.0
	var stroke_width : float = 1.0
	var stroke_dasharray : String = "" # Format: "5,5" or "5 5" for dash pattern
	var stroke_dashoffset : float = 0.0

class Polygon extends Shape:
	const name = 'polygon'
	var points : Array[Vector2]

class Rect extends Shape:
	const name = 'rect'
	var x : float
	var y : float
	var width : float
	var height : float
	var rx : float
	var ry : float

class Circle extends Shape:
	const name = 'circle'
	var cx : float
	var cy : float
	var r : float

class Line extends Shape:
	const name = 'line'
	var x1 : float
	var y1 : float
	var x2 : float
	var y2 : float
