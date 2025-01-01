extends RichTextLabel
class_name LogGUI


signal content_updated(bbcode:String)

@export var log : NativeLog

@onready var log_message_style_by_type := {
	LogMessageType.LOG_DEFAULT : CVarRef.new("core.logs.styles.default", null, "[color=d0d0d0]"),
	LogMessageType.LOG_INFO : CVarRef.new("core.logs.styles.information", null, "[color=d0d0d0]"),
	LogMessageType.LOG_WARNING : CVarRef.new("core.logs.styles.warning", null, "[color=ffffd0]"),
	LogMessageType.LOG_ERROR : CVarRef.new("core.logs.styles.error", null, "[color=ffd0d0]"),
}


#@onready var log_style_native_default :=
#@onready var log_style_error := CVarRef.new("core.logs.styles.error", "9e8e795c-a1aa91a9-14594e0b-a0a5c062-6628")
#@onready var log_style_warning := CVarRef.new("core.logs.styles.warning", "9e8e795c-a1aa91a9-14594e0b-a0a5c062-6628")

const MAX_LOGS = 128

var log_buffer_count = 0


enum LogMessageType {
	LOG_DEFAULT,
	LOG_INFO,
	LOG_WARNING,
	LOG_ERROR,
}



@export var console_input:LineEdit

func _ready():
	log.info_msg_received.connect(push_content.bind(LogMessageType.LOG_DEFAULT))
	log.error_msg_received.connect(push_content.bind(LogMessageType.LOG_ERROR))
	log.warning_msg_received.connect(push_content.bind(LogMessageType.LOG_WARNING))


func push_content(data : String, log_message_type: LogMessageType):
	#if data.begins_with("LOG"):
		#return
	#assert(false)
	#text += str("LOG STYLE = ", log_message_style_by_type[log_message_type].cvar_path)
	if log_buffer_count > MAX_LOGS:
		text = ""
		log_buffer_count = 0

	text += log_message_style_by_type[log_message_type].value
	text += data

	# Close all BB tags at the end of the message
	if (log_message_style_by_type[log_message_type].value).contains("[b]"):
		if not (log_message_style_by_type[log_message_type].value).contains("[/b]"):
			text += "[/b]"
	if (log_message_style_by_type[log_message_type].value).contains("[i]"):
		if not (log_message_style_by_type[log_message_type].value).contains("[/i]"):
			text += "[/i]"
	if (log_message_style_by_type[log_message_type].value).contains("[color"):
		if not (log_message_style_by_type[log_message_type].value).contains("[/color]"):
			text += "[/color]"

	#text += log_message_style_by_type[LogMessageType.LOG_DEFAULT].value
	text += "\n"


func clear_content():
	clear()
	#log_buffer_count += 1
	#else:
		#text += data
		#text += "\n"
