# for chat communication
# can be global or local in Game, or exist on/inside a 3D object
# radios can be connected  to multiple channels
# a character can be connected to multiple channels
# for example team, or everyone channels for a game.
# some channels can be exclusive, so only certain characters are allowed to join
extends Resource
class_name RadioChannel

@export var channel_name = ""
@export var channel_id = 0
@export var welcome_message = ""

## TODO make custom resource for saving.
var broadcast_log : Array[String] : set = recieve_data # FIXME this is weird - why use a setter here? -unfa
var connected_radios : Array[RID]


func recieve_data(content):
	broadcast_log.append(content)
	#Core.lf_log(Radio.RADIO_LOG_PREFIX + content)
