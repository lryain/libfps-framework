@abstract class_name GameMode
extends Resource

# TODO validate property?
## will not close when nobody is on.
@export var wait_for_others = true
## cheats are enabled
@export var cheats_enabled = false
##


@export_category("Rounds")
##
@export var use_rounds = false
@export var rounds = 0
@export var round_time = 0

## FFA or not
@export var use_teams = false
@export var teams : Array[Team]

@export var loose_condition : String
@export var win_condition : String
