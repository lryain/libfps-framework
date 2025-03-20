## Liblast Logger
class_name Logger
extends CoreService

enum MessageType {NONE, INFO, WARNING, QUESTION, ERROR, SUCCESS, PANIC, MAX}

## Multiplayer API override; GameState should set this
static var _multiplayer : MultiplayerAPI

static var _log_history : PackedStringArray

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


static func _get_message_type_symbol(message_type : MessageType) -> String:
	match message_type:
		MessageType.NONE:
			return "·"
		MessageType.INFO:
			return "ℹ"
		MessageType.WARNING:
			return "❕"
		MessageType.QUESTION:
			return "❔"
		MessageType.ERROR:
			return "❌"
		MessageType.SUCCESS:
			return "✅"
		MessageType.PANIC:
			return "🔥"
		_:
			return " "

		# Other possibly useful symbols: ❎❌❌🕱✅☑🗹🛈ℹ❗❕◉◎⌁⚡


static func log(what : Variant, message_type := MessageType.NONE) -> void:
	var pid : int

	if is_instance_valid(_multiplayer):
		pid = _multiplayer.get_unique_id()
	#elif is_instance_valid(multiplayer):
		#pid = multiplayer.get_unique_id()
	else:
		pid = -1

	var log_color : Color
	var log_prefix : String

	match pid:
		-1: # OFFLINE
			log_color = Color.WHITE_SMOKE
			log_prefix = ""
		1: # SERVER
			log_color = Color.MEDIUM_VIOLET_RED
			log_prefix = "SRV"
		_: # CLIENT
			log_color = _get_color_from_pid(pid)
			log_prefix = str(pid).left(3)

	# Convert the log message to a string, trying to do a clean job
	var args : Array = []
	args.append(log_color.to_html(false)) # color
	args.append(_get_message_type_symbol(message_type))
	args.append(log_prefix)
	var msg : String = ''
	if what is Array:
		for i in what:
			msg += str(str(i).strip_edges()) + ' '
	else:
		msg = str(what)
	msg.strip_edges()

	args.append(msg)

	var final_msg = "[color=%s]%c [b]%s[/b] [i]%s" % args

	_log_history.append(final_msg)
	print_rich(final_msg)

	#message_logged.emit(final_msg, message_type)
