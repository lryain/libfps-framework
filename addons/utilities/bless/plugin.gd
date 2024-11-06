@tool
extends EditorPlugin
class_name BlessPlugin

func _enter_tree():
	pass

func _exit_tree():
	# Clean-up of the plugin goes here.
	## we dont clean up the path hash/ UUID... try and keep hold of it!
	pass
