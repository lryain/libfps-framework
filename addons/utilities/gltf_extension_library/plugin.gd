@tool
extends EditorPlugin
var library = []

## TODO RE-ADD gizmo (from seat?)

## if this list gets very long, we can one day procedurally import these classes.
func _init():
	var load_order = [
					GLTFDocumentExtensionGODOTNodeLock.new(),
					GLTFDocumentExtensionKHRNodeVisibility.new(),
					GLTFDocumentExtensionKHR_XMP.new(),
					GLTFDocumentExtensionOMIPhysicsFilter.new(),
					GLTFDocumentExtensionOMIPhysicsJoint.new(),
					GLTFDocumentExtensionOMISpawnPoint.new(),
					GLTFDocumentExtensionKHRAudioEmitter.new(),
					GLTFDocumentExtensionOMIVehicle.new(),
					GLTFDocumentExtensionOMISeat.new(),
				]
	library = load_order

func _enter_tree() -> void:
	for extension in library:
		GLTFDocument.register_gltf_document_extension(extension, true)

func _exit_tree():
	for extension in library:
		GLTFDocument.unregister_gltf_document_extension(extension)
