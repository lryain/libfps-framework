extends Resource
class_name GLTFExtensionLibrary

var library = []

## if this list gets very long, we can one day procedurally import these classes.
func _init():
	var load_order = [ 
					GLTFDocumentExtensionOMIVehicle,
					GLTFDocumentExtensionOMISeat,
					GLTFDocumentExtensionOMISpawnPoint,
					GLTFDocumentExtensionOMIPhysicsJoint,
					GLTFDocumentExtensionKHR_XMP,
				]
	library = load_order
	# now, all you do is GLTFExtensionLibrary.new() 
