@tool
extends EditorPlugin

var path = "res://addons/gltf_extension_library/extensions/"
var abstract = "GLTFDocumentExtensionPackage"
var extensions = []


func load_extensions():
	extensions = DirAccess.get_directories_at(path)
	
	for extension in extensions:
		var cls = str(extension).split("_")
		cls[0] = cls[0].to_upper()
		for i in range(1, cls.size()):
			cls[i] = cls[i].capitalize()
		var cls_name = ""
		for part in cls:
			cls_name += part
		var extension_class = abstract + cls_name
		print("Attempting to create extension class: ", extension_class)
		
		var ext = ClassFactory.create(extension_class)
		if ext == null:
			print("Failed to create extension class: ", extension_class)
			continue
		
		print("Created extension instance: ", ext)
		GLTFDocument.register_gltf_document_extension(ext, true)
			
		

func _enter_tree() -> void:
	load_extensions()

	## TODO what do about gizmo ?
	#add_node_3d_gizmo_plugin(seat_gizmo_plugin)


#func _exit_tree():
	#remove_node_3d_gizmo_plugin(seat_gizmo_plugin)
