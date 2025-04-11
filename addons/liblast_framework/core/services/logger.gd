## Liblast Logger
class_name Logger
extends CoreService

enum MessageType {NONE, INFO, WARNING, QUESTION, ERROR, SUCCESS, PANIC, PASSTHROUGH, RADIO, PROMPT, MAX}

## An invisible prefix character that is usedfor all messages printed to stdout through the Logger service
## The NativeLog LogSource uses that character to avoid Logger's rich_print() to get fed back to Logger again
const INVISIBLE_PREFIX = char(1)

## Multiplayer API override; GameState should set this
static var instance_identifier : String
static var _multiplayer: MultiplayerAPI

static var _log_history: Array[Dictionary]

static var _log_history_access_semaphore: Semaphore


static func _static_init() -> void:
	_log_history_access_semaphore = Semaphore.new()
	_log_history_access_semaphore.post(1)


## Generate a unique color from a network peer id
static func _get_color_from_id(id: Variant) -> Color:
	var color : Color
	var hue = roundf(fmod(float(hash(id)) / 10000.0, 1) * 16) / 16.0;
	color = Color.from_ok_hsl(hue, 1, 0.85)
	return color


## Set multiplayer API override
func set_multiplayer(new_multiplayer: MultiplayerAPI):
	_multiplayer = new_multiplayer


static func style_message(what: Variant, message_type: MessageType, use_instance_id: bool = false) -> String:
	var id_instance_color : Color
	var log_instance_id : String

	if use_instance_id:
		var pid : int

		if is_instance_valid(_multiplayer):
			pid = _multiplayer.get_unique_id()
		#elif is_instance_valid(multiplayer):
			#pid = multiplayer.get_unique_id()
		else:
			pid = -1
		match pid:
			-1: # OFFLINE
				id_instance_color = Color.WHITE_SMOKE
				log_instance_id = instance_identifier
			1: # SERVER
				id_instance_color = Color.MEDIUM_VIOLET_RED
				log_instance_id = "SRV"
			_: # CLIENT
				id_instance_color = _get_color_from_id(pid)
				log_instance_id = str(pid).left(3)

	# Convert the log message to a string, trying to do a clean job


	var style = _get_message_type_style(message_type)

	# gather imporant style and id parameters to make it easier to format the string later
	var params: Dictionary
	params['prefix'] = style.prefix
	params['color'] = style.color
	if use_instance_id:
		params['id'] = log_instance_id
		params['id_color'] = id_instance_color
	var msg : String = ''
	if what is Array:
		for i in what:
			msg += str(str(i).strip_edges()) + ' '
		msg = msg.strip_edges(false, true) # cut dangling space
	else:
		msg = str(what) # core message

	# adding styling to the message
	var styled_msg = "[color=%s]%s[/color]" % [style.color.to_html(false), msg]
	if style.bold:
		styled_msg = "[b]%s[/b]" % styled_msg
	if style.italic:
		styled_msg = "[i]%s[/i]" % styled_msg
	styled_msg.strip_edges()

	var final_msg
	if log_instance_id.is_empty() or use_instance_id == false: # without instance ID
		final_msg = ("[color=%s][b]%s[/b][/color]\t%s") % [params.color.to_html(false), params.prefix, styled_msg]
	else: # with instance ID
		final_msg = ("[b][color=%s]%s[/color] [color=%s]%s[/color]\t[/b]%s") % [
					params.color.to_html(false),
					params.prefix,
					params.id_color.to_html(false),
					params.id,
					styled_msg,
				]

	return final_msg


static func _get_message_type_style(message_type : MessageType) -> Dictionary:
	var style_name = str(MessageType.keys()[message_type]).to_lower()
	if CVars.get_cvar_from_path("core.logs.styles.%s" % [style_name]) : #and message_type != MessageType.NONE:
		var style = {
			"prefix": CVars.get_cvar_from_path("core.logs.styles.%s.prefix" % style_name).value,
			"color": CVars.get_cvar_from_path("core.logs.styles.%s.color" % style_name).value,
			"bold": CVars.get_cvar_from_path("core.logs.styles.%s.bold" % style_name).value,
			"italic": CVars.get_cvar_from_path("core.logs.styles.%s.italic" % style_name).value,
		}
		return style
	else:
		# in case we can't get valid style CVars for the specified message_type,
		# here's fallback defaults - if you see the "---" prefix in the console,
		# you know that was styled before Logger initialized the style conmfiguration.
		return {
			"prefix": "---",
			"color": Color.GRAY,
			"bold": false,
			"italic": false,
			}


static func log(what : Variant, message_type := MessageType.NONE) -> void:
	var styled_message_no_id = style_message(what, message_type, false)
	var styled_message_with_id = style_message(what, message_type, true)

	if _log_history_access_semaphore is not Semaphore:
		_log_history_access_semaphore = Semaphore.new()
		_log_history_access_semaphore.post(1)

	_log_history_access_semaphore.wait()
	_log_history.append({"styled_message": styled_message_no_id, "message_type": message_type, "message": what})
	# INVISIBLE_PREFIX is used in NativeLog to prevent logs from here to be fed back into the console
	# without filtering the messages printed from Logger, there's an absolute chaos going on
	print_rich(INVISIBLE_PREFIX + styled_message_with_id)
	_log_history_access_semaphore.post(1)


func _ready() -> void:
	# Initialize the Logger configuration

	while not CVars.is_ready:
		await get_tree().process_frame

	#var base_tree = core.parent_tree

	var base_tree = CVarTree.new()
	base_tree.tree_name = "logger"
	base_tree.description = "Logger service configuration"
	base_tree.root_path = "core.logger"
	base_tree.priority = 1
	#var core =  CVarDirectory.new(base_tree, &"logs")

	var logs = CVarDirectory.new(base_tree, &"logger", "logger configuration")
	var styles = CVarDirectory.new(base_tree, &"styles", "BBcode styling information for each log messge type")
	#core.add(logs)

	base_tree.root_dir = logs
	logs.parent_path = "core"
	logs.add(styles)

	var log_styles: Array

	Logger.log("Logger: initializing log style configuration", MessageType.INFO)

	log_styles.append(CVarDirectory.new(base_tree, &"none").with([
		CVar.new(&"color", Color("808080")),
		CVar.new(&"prefix", " · ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"info").with([
		CVar.new(&"color", Color("80a0ff")),
		CVar.new(&"prefix", "[·]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"error").with([
		CVar.new(&"color", Color("ff6060")),
		CVar.new(&"prefix", "[X]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", true),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"warning").with([
		CVar.new(&"color", Color("ffa020")),
		CVar.new(&"prefix", "[!]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", true),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"question").with([
		CVar.new(&"color", Color("ffff60")),
		CVar.new(&"prefix", "[?]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"success").with([
		CVar.new(&"color", Color("60ffa0")),
		CVar.new(&"prefix", "[✓]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"panic").with([
		CVar.new(&"color", Color("ff3030")),
		CVar.new(&"prefix", "[↯]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", true),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"passthrough").with([
		CVar.new(&"color", Color("808080")),
		CVar.new(&"prefix", "   ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", true),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"radio").with([
		CVar.new(&"color", Color("b0b0ff")),
		CVar.new(&"prefix", "[R]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", true),
		]))

	log_styles.append(CVarDirectory.new(base_tree, &"prompt").with([
		CVar.new(&"color", Color("b0ffb0")),
		CVar.new(&"prefix", " > ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))

	styles.add(log_styles)
	base_tree.update_index()

	CVars.add_tree_to_stack(base_tree)

	services.Commands.add_command(&"logger_test", _self_test, [], 0, "prints out all possible logger message types to check the styling")

	# CoreService standard stuff - reports this Core Servie as ready
	super()


func _self_test():
	Logger.log("None type message test", MessageType.NONE)
	Logger.log("Passthrough type message test", MessageType.PASSTHROUGH)
	Logger.log("Info type message test", MessageType.INFO)
	Logger.log("Warning type message test", MessageType.WARNING)
	Logger.log("Question type message test", MessageType.QUESTION)
	Logger.log("Error type message test", MessageType.ERROR)
	Logger.log("Succcess type message test", MessageType.SUCCESS)
	Logger.log("Panic message test", MessageType.PANIC)
	Logger.log("Radio message test", MessageType.RADIO)
	Logger.log("Prompt message test", MessageType.PROMPT)
