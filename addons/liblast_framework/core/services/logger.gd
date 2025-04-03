## Liblast Logger
class_name Logger
extends CoreService

enum MessageType {NONE, INFO, WARNING, QUESTION, ERROR, SUCCESS, PANIC, PASSTHROUGH, RADIO, MAX}

## An invisible prefix character that is usedfor all messages printed to stdout through the Logger service
## The NativeLog LogSource uses that character to avoid Logger's rich_print() to get fed back to Logger again
const INVISIBLE_PREFIX = char(1)

## Multiplayer API override; GameState should set this
static var instance_identifier : String
static var _multiplayer : MultiplayerAPI

static var _log_history : Array[Dictionary]

#static var message_prefix_by_type: Dictionary = {
	#MessageType.NONE: " · ",
	#MessageType.INFO: '[color=80a0ff][ℹ][/color]',
	#MessageType.WARNING: "[color=ffa020][!][/color]",
	#MessageType.QUESTION: "[color=20ff2f][?][/color]",
	#MessageType.ERROR: "[color=ff2020][x][/color]",
	#MessageType.SUCCESS: "[color=20ff80][✓][/color]",
	#MessageType.PANIC: "[color=ff2020][💀]",
	#MessageType.PASSTHROUGH: "[color=808080] - [/color]",
	#}

	#MessageType.NONE: " ",
	#MessageType.INFO: "ℹ",
	#MessageType.WARNING: "❗",
	#MessageType.QUESTION: "❔",
	#MessageType.ERROR: "❌",
	#MessageType.SUCCESS: "✅",
	#MessageType.PANIC: "🔥",
	#MessageType.PASSTHROUGH: "⌁",



#signal message_logged(message: String, message_type: MessageType)

## Generate a unique color from a network peer id
static func _get_color_from_pid(pid : int) -> Color:
	var color : Color
	var hue = roundf(fmod(float(pid) / 10000.0, 1) * 16) / 16.0;
	color = Color.from_ok_hsl(hue, 1, 0.85)
	return color


## Set multiplayer API override
func set_multiplayer(new_multiplayer: MultiplayerAPI):
	_multiplayer = new_multiplayer


static func style_message(what: Variant, message_type: MessageType) -> String:
	var pid : int

	if is_instance_valid(_multiplayer):
		pid = _multiplayer.get_unique_id()
	#elif is_instance_valid(multiplayer):
		#pid = multiplayer.get_unique_id()
	else:
		pid = -1

	var id_instance_color : Color
	var log_instance_id : String

	match pid:
		-1: # OFFLINE
			id_instance_color = Color.WHITE_SMOKE
			log_instance_id = instance_identifier
		1: # SERVER
			id_instance_color = Color.MEDIUM_VIOLET_RED
			log_instance_id = "SRV"
		_: # CLIENT
			id_instance_color = _get_color_from_pid(pid)
			log_instance_id = str(pid).left(3)

	# Convert the log message to a string, trying to do a clean job
	var args : Array = []

	var style = _get_message_type_style(message_type)

	args.append(style.prefix) # 1 prefix
	args.append(id_instance_color.to_html(false)) # 2 color
	args.append(log_instance_id) # 3 ID
	var msg : String = ''
	if what is Array:
		for i in what:
			msg += str(str(i).strip_edges()) + ' '
	else:
		msg = str(what) # core message

	# adding styling to the message
	msg = "[color=%s]%s[/color]" % [style.color.to_html(false), msg]
	if style.bold:
		msg = "[b]%s[/b]" % msg
	if style.italic:
		msg = "[i]%s[/i]" % msg
	msg.strip_edges()

	args.append(msg) # message

	var final_msg
	if args.is_empty():
		final_msg = msg
	else:			#1			#2			#3																		#4
		final_msg = ("%s[color=%s]" + (" [b]%s[/b][/color]" if not log_instance_id.is_empty() else "%s[/color]") + " %s") % args

	return final_msg


static func _get_message_type_style(message_type : MessageType) -> Dictionary:
	if CVars.get_cvar_from_path("core.logs.styles.style_name") != null: #and message_type != MessageType.NONE:
		var style_name = str(MessageType.keys()[message_type]).to_lower()
		var style = {
			"prefix": CVars.get_cvar_from_path("core.logs.styles.%s.prefix" % style_name).value,
			"color": CVars.get_cvar_from_path("core.logs.styles.%s.color" % style_name).value,
			"bold": CVars.get_cvar_from_path("core.logs.styles.%s.bold" % style_name).value,
			"italic": CVars.get_cvar_from_path("core.logs.styles.%s.italic" % style_name).value,
		}
		return style
	else:
		# in case we can't get valid style CVars for the specified message_type,
		# let's use some fallaback defaults
		#Logger.log("Logger: cannot get style information for Log MesageType %s, using fallback values instead" % \
				#MessageType.keys()[message_type], MessageType.NONE)
		return {
			"prefix": "   ",
			"color": Color.GRAY,
			"bold": false,
			"italic": false,
			}

# Other possibly useful symbols: ❎❌❌🕱✅☑🗹🛈ℹ❗❕◉◎⌁⚡


static func log(what : Variant, message_type := MessageType.NONE) -> void:
	var styled_message = style_message(what, message_type)
	_log_history.append({"message": styled_message , "message_type": message_type})
	print_rich(INVISIBLE_PREFIX + styled_message)

	#message_logged.emit(final_msg, message_type)

func _ready() -> void:
	### LOG STYLES
	var core: CVarDirectory = CVars.get_cvar_from_path(&"core")
	var base_tree = core.parent_tree
	var logs = CVarDirectory.new(base_tree, &"logs", "logger configuration")
	var styles = CVarDirectory.new(base_tree, &"styles", "rich print style BBtag strings to be used for console and stdout as prefixes")
	core.add(logs)
	logs.add(styles)

	var log_styles: Array

	#log_styles.append(CVar.new(&"none",		"[color=ffdd44]")) #
	#log_styles.append(CVar.new(&"info",		"[color=d0d0d0]"))
	#log_styles.append(CVar.new(&"error",	"[b][color=ff4444]"))
	#log_styles.append(CVar.new(&"warning",	"[color=ffff44]"))
	#log_styles.append(CVar.new(&"question",	"[color=909090]"))
	#log_styles.append(CVar.new(&"success",	"[color=303090]"))
	#log_styles.append(CVar.new(&"failure",	"[color=ff8080]"))
	#log_styles.append(CVar.new(&"panic",	"[b][color=909090]"))
	#log_styles.append(CVar.new(&"radio",	"[color=b0b0ff]"))

	Logger.log("Logger: initializing log style configuration")

	log_styles.append(CVarDirectory.new(base_tree, &"none").with([
		CVar.new(&"color",	Color("808080")),
		CVar.new(&"prefix", " · ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"info").with([
		CVar.new(&"color",	Color("80a0ff")),
		CVar.new(&"prefix", "[ℹ]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"error").with([
		CVar.new(&"color",	Color("ff2020")),
		CVar.new(&"prefix", "[x]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", true),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"warning").with([
		CVar.new(&"color",	Color("ffa020")),
		CVar.new(&"prefix", "[!]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"question").with([
		CVar.new(&"color",	Color("20ff2f")),
		CVar.new(&"prefix", "[ℹ]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"success").with([
		CVar.new(&"color",	Color("20ff80")),
		CVar.new(&"prefix", "[✓]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	#log_styles.append(CVaDirectoryr.new(&"failure",	"[color=ff8080]"))
	log_styles.append(CVarDirectory.new(base_tree, &"panic").with([
		CVar.new(&"color",	Color("ff2020")),
		CVar.new(&"prefix", "[↯]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"passthrough").with([
		CVar.new(&"color",	Color("808080")),
		CVar.new(&"prefix", "  ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", true),
		]))
	log_styles.append(CVarDirectory.new(base_tree, &"radio").with([
		CVar.new(&"color",	Color("b0b0ff")),
		CVar.new(&"prefix", "[R]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italic", false),
		]))

	styles.add(log_styles)
	base_tree.update_index()

	Logger.log("Logger: done", Logger.MessageType.SUCCESS)


	#MessageType.NONE: " · ",
	#MessageType.INFO: '[color=80a0ff][ℹ][/color]',
	#MessageType.WARNING: "[color=ffa020][!][/color]",
	#MessageType.QUESTION: "[color=20ff2f][?][/color]",
	#MessageType.ERROR: "[color=ff2020][x][/color]",
	#MessageType.SUCCESS: "[color=20ff80][✓][/color]",
	#MessageType.PANIC: "[color=ff2020][💀]",
	#MessageType.PASSTHROUGH: "[color=808080] - [/color]",
	#MessageType.RADIO: "[color=808080] - [/color]",
	#}


	self.log("self-test following:", MessageType.NONE)
	_self_test()

	super()


func _self_test():
	Logger.log("None type message test", MessageType.NONE)
	Logger.log("Info type message test", MessageType.INFO)
	Logger.log("Warning type message test", MessageType.WARNING)
	Logger.log("Question type message test", MessageType.QUESTION)
	Logger.log("Error type message test", MessageType.ERROR)
	Logger.log("Succcess type message test", MessageType.SUCCESS)
	Logger.log("Panic message test", MessageType.PANIC)
	Logger.log("Radio message test", MessageType.RADIO)
