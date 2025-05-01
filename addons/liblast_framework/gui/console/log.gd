extends RichTextLabel
class_name LogGUI

signal content_updated(bbcode:String)

@export var log_sources : Array[LogSource]
@export var console_input: LineEdit


func _ready():
	for log_source in log_sources:
		log_source.log_message_recieved.connect(_on_log_message_recieved)


func _on_log_message_recieved(msg: Variant, message_type: Logger.MessageType):
	append_text(Logger.style_message(msg, message_type))
	newline()


func clear_content():
	clear()
