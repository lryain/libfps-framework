# for chat communication
# maps/game_modes will have a global radio device to connect users to the global chat channel
# each team will have a radio channel

# a user will have a radio and send/receive messages
# on the channels they are currently tuned into
# when a user sends a message, it gets added to the channel's broadcast log

# there could be some inventive game modes that use radio channels
# as part of the gameplay, like a police force and robbers
# or as part of the environment, like a radio station


class_name Radio
extends Device

@export var id = randi()
@export var connected_channels : Array[RadioChannel]


func _ready():
	#Logger.log("radio online.", Logger.MessageType.RADIO)
	Logger.log("radio id:" + str(id) + " owner " + str(owner.name), Logger.MessageType.RADIO)
	#Logger.log("radio connecting....", Logger.MessageType.RADIO)
	# FIXME - owner.owner is a really bad idea. Radio needs to use a reference it is passed down form above,
	# doing stuff like this assumes the node tree structure will remain intact, and it's a silent trap for
	# the future you (- unfa)
	#Logger.log("radio trying map: " + str(owner.owner.name), Logger.MessageType.RADIO)

	# FIXME - again, we need to have a reference given from above!
	if owner.owner is Map:
		var map = owner.owner
		connected_channels.append(map.global_radio)
		var global = map.global_radio as RadioChannel

		global.broadcast_log

	if connected_channels.size() == 0:
		Logger.log("no radio channels connected..", Logger.MessageType.RADIO)
	else:
		for channel in connected_channels:
			Logger.log("radio connected to " + channel.channel_name, Logger.MessageType.RADIO)
			#print("connected users :", channel.connected_users)
			Logger.log(channel.welcome_message, Logger.MessageType.RADIO)
