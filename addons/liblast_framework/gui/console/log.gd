extends RichTextLabel
class_name LogGUI

signal content_updated(bbcode:String)

@export var log_sources : Array[LogSource]

@export var console_input: LineEdit

#@onready var log_message_style_by_type := {
	#Logger.MessageType.NONE : CVarRef.new("core.logs.styles.default", null, "[color=d0d0d0]"),
	#Logger.MessageType.INFO : CVarRef.new("core.logs.styles.information", null, "[color=d0d0d0]"),
	#Logger.MessageType.WARNING : CVarRef.new("core.logs.styles.warning", null, "[color=ffffd0]"),
	#Logger.MessageType.ERROR : CVarRef.new("core.logs.styles.error", null, "[color=ffd0d0]"),
#}


func _ready():
	for log_source in log_sources:
		log_source.log_message_recieved.connect(_on_log_message_recieved)


func _on_log_message_recieved(msg: Variant, message_type: Logger.MessageType):
	append_text(Logger.style_message(msg, message_type))
	newline()


func clear_content():
	clear()
