@tool
extends EditorPlugin


var khr_node_visibility_ext := KHRNodeVisibilityGLTFDocumentExtension.new()


func _enter_tree() -> void:
	GLTFDocument.register_gltf_document_extension(khr_node_visibility_ext)


func _exit_tree() -> void:
	GLTFDocument.unregister_gltf_document_extension(khr_node_visibility_ext)
