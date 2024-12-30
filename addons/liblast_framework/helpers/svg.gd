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
	
	
	elif element is Group:
		tag_str += ' id="%s"' % element.id
	elif element is Use:
		tag_str += ' href="#%s" x="%.2f" y="%.2f"' % [element.href, element.x, element.y]
	elif element is Shape:
		# Handle fill
		if element.use_context_fill:
			tag_str += ' fill="context-fill"'
		elif element.fill.a == 0:
			tag_str += ' fill="none"'
		else:
			tag_str += ' fill="%s"' % ["#" + element.fill.to_html(false)]
		
		# Handle fill opacity
		if element.use_context_fill_opacity:
			tag_str += ' fill-opacity="context-fill-opacity"'
		elif element.fill_opacity != 1.0:
			tag_str += ' fill-opacity="%.2f"' % element.fill_opacity
		
		# Handle stroke
		if element.use_context_stroke:
			tag_str += ' stroke="context-stroke"'
		else:
			tag_str += ' stroke="%s"' % ["#" + element.stroke.to_html(false)]
		
		# Handle stroke opacity
		if element.use_context_stroke_opacity:
			tag_str += ' stroke-opacity="context-stroke-opacity"'
		else:
			tag_str += ' stroke-opacity="%.2f"' % element.stroke_opacity
		
		# Handle stroke width
		if element.use_context_stroke_width:
			tag_str += ' stroke-width="context-value"'
		else:
			tag_str += ' stroke-width="%.2f"' % element.stroke_width
		
		# Handle stroke dash array
		if element.use_context_stroke_dasharray:
			tag_str += ' stroke-dasharray="context-value"'
		elif element.stroke_dasharray != "":
			tag_str += ' stroke-dasharray="%s"' % element.stroke_dasharray
		
		# Handle stroke dash offset
		if element.use_context_stroke_dashoffset:
			tag_str += ' stroke-dashoffset="context-value"'
		elif element.stroke_dashoffset != 0.0:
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
	## HACK ???
	var viewbox_min_x : float
	var viewbox_min_y : float
	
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
	var stroke_opacity : float = 1.0  # Changed from int to float for better opacity control
	var stroke_width : float = 1.0    # Changed from int to float for more precise control
	var stroke_dasharray : String = "" # Format: "5,5" or "5 5" for dash pattern
	var stroke_dashoffset : float = 0.0
	
	# Context properties
	var use_context_fill : bool = false
	var use_context_fill_opacity : bool = false
	var use_context_stroke : bool = false
	var use_context_stroke_opacity : bool = false
	var use_context_stroke_width : bool = false
	var use_context_stroke_dasharray : bool = false
	var use_context_stroke_dashoffset : bool = false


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
