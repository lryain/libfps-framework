@tool
extends EditorPlugin

var extensions = GLTFExtensionLibrary.new()

func load_extensions():
	for extension in extensions.library:
		GLTFDocument.register_gltf_document_extension(extension, true)



func _enter_tree() -> void:
	load_extensions()

	## TODO what do about gizmo ?
	#add_node_3d_gizmo_plugin(seat_gizmo_plugin)


#func _exit_tree():
	#remove_node_3d_gizmo_plugin(seat_gizmo_plugin)
