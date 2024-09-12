extends RichTextLabel
class_name LogGUI


signal content_updated(bbcode:String)

@export var log : NativeLog

const MAX_LOGS = 128

var log_buffer_count = 0


@export var console_input:LineEdit


func _ready():
	log.info_msg_received.connect(push_content)
	#log.error_msg_received.connect(push_content)
	#log.warning_msg_received.connect(push_content)


func push_content(data : String):
	if log_buffer_count > MAX_LOGS:
		text = ""
		log_buffer_count = 0
	text += data
	text += "\n"


func clear_content():
	clear()
	#log_buffer_count += 1
	#else:
		#text += data
		#text += "\n"
