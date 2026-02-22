## Manages user focus, mouse grabbing,enmabling/disabling player character control etc.
extends CoreService
class_name Focus

enum Target {NONE, AWAY, LOADING, MENU, CONSOLE, LOBBY, GAME, CHAT}

#@onready var current := CVarRef.new("runtime.focus.current", null, Target.NONE)
#@onready var previous := CVarRef.new("runtime.focus.previous", null, Target.NONE)


func _ready() -> void:
	CVars.get_cvar_from_path("runtime.focus.current").set_owner()
	CVars.get_cvar_from_path("runtime.focus.previous").set_owner()
	super()


static func change(new_focus_target: Target) -> void:
	if new_focus_target == CVars.get_cvar_from_path("runtime.focus.current").value:
		push_error("Focus: attempting to change focus to the same target as before!", Log.Type.PANIC)
		return
	CVars.get_cvar_from_path("runtime.focus.previous").value = CVars.get_cvar_from_path("runtime.focus.current").value
	CVars.get_cvar_from_path("runtime.focus.current").value = new_focus_target


static func change_back() -> void:
	var temp = CVars.get_cvar_from_path("runtime.focus.current").value
	CVars.get_cvar_from_path("runtime.focus.current").value = CVars.get_cvar_from_path("runtime.focus.previous").value
	CVars.get_cvar_from_path("runtime.focus.previous").value = CVars.get_cvar_from_path("runtime.focus.current").value


static func toggle_menu() -> void:
	if CVars.get_cvar_from_path("runtime.focus.current").value == Target.MENU:
		change_back()
	else:
		change(Target.MENU)
