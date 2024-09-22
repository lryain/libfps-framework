extends Node
class_name EntityComponentSystem

@export var world_node: Node3D

var world: World3D
var scenario: RID

var cubes = []  
var frame_count = 0  

class TestCube:
	var cube: RID
	var time_passed: float = 0.0  
	var initial_position: Vector3  
	var speed: float  
	var index: int  

	func _init(scenario: RID, position: Vector3, index: int):
		self.initial_position = position
		self.index = index 
		var test_cube = RenderingServer.get_test_cube()
		cube = RenderingServer.instance_create()
		RenderingServer.instance_set_base(cube, test_cube)
		RenderingServer.instance_set_scenario(cube, scenario)

		RenderingServer.instance_set_transform(cube, Transform3D(Basis(), initial_position))
		speed = randf_range(0.5, 2.0)

	func _process(delta, frame_count):
		time_passed += delta * speed 
		var y_offset = sin(time_passed)
		var new_transform = Transform3D(Basis(), initial_position + Vector3(0, y_offset, 0))
		RenderingServer.instance_set_transform(cube, new_transform)

# Main class
func _ready():
	world = world_node.get_world_3d()
	scenario = world.scenario

	# Spawn 50,000 cubes
	for i in range(50000):
		# Randomize position for each cube (adjust as needed)
		var random_position = Vector3(randf() * 1000 - 50, randf() * 100 - 50, randf() * 1000 - 50)
		var stagger_index = int(randi_range(1, 4))  # Random index for stagger, e.g., between 1 and 3
		var cube = TestCube.new(scenario, random_position, stagger_index)
		cubes.append(cube)

#func _process(delta):
	## Increment the frame counter every frame
	#frame_count += 1
	#
	## Call the _process function of each cube with staggered updates
	#for cube in cubes:
		#cube._process(delta, frame_count)
