class_name BlessProfile
extends Resource 

@export_category("Game")
@export var game = ""
@export var game_engine = "Godot Engine"
#@export var game_version = Engine.get_version_info()

@export_category("Game Objects")
@export var classes : Array[GDScript] # or Script
@export var scenes : Array[PackedScene] # or Script

@export_category("Resource Directories")
@export_dir var audio_music: Array[String]
@export_dir var audio_sfx: Array[String]
@export_dir var textures: Array[String]
@export_dir var materials: Array[String]
# hmmm
#@onready var game_path = OS.get_executable_path().get_base_dir()
