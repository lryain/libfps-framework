# holds state of a Player (ethereal entity controlling a character)
class_name PlayerState
extends Resource

@export var peer_id: int
@export var role: GamePeer.Role
@export var ping_to_server_msec: int
@export var name: String = "player"
@export var display_name: String = "Default Player Name"
