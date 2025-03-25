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


func _on_log_message_recieved(msg: String, message_type: Logger.MessageType):
	#var style : String
	#if log_message_style_by_type.keys().has(message_type):
		#style = log_message_style_by_type[message_type].value
	#var line = msg
	#pop_all()

	# Close all BB tags at the end of the message

	#if (style).contains("[b]"):
		#if not (style).contains("[/b]"):
			#line += "[/b]"
	#if (style).contains("[i]"):
		#if not (style).contains("[/i]"):
			#line += "[/i]"
	#if (style).contains("[color"):
		#if not (style).contains("[/color]"):
			#line += "[/color]"

	#text += log_message_style_by_type[Logger.MessageType.NONE].value
	#line += "\n\n"

	append_text(msg)
	newline()


func clear_content():
	clear()
