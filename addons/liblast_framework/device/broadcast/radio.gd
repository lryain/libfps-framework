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

@export var radio_log_style := CVarRef.new("core.logs.styles.radio", "ebd2ca53-6dab91a9-14594e0b-a6a5c062-6628")
var radio_log_prefix = "RADIO "

@export var id = randi()
@export var connected_channels : Array[RadioChannel]


func _ready():
	radio_log_style.link_property(self, "radio_log_prefix")


	Core.lf_log(radio_log_prefix + "radio online.")
	Core.lf_log(radio_log_prefix + "radio id:" + str(id) + " owner " + str(owner.name))
	Core.lf_log(radio_log_prefix + "radio connecting....")
	Core.lf_log(radio_log_prefix + "radio trying map: " + str(owner.owner.name))

	if owner.owner is Map:
		var map = owner.owner
		connected_channels.append(map.global_radio)
		var global = map.global_radio as RadioChannel

		global.broadcast_log

	if connected_channels.size() == 0:
		Core.lf_log(radio_log_prefix + "no radio channels connected..")
	else:
		for channel in connected_channels:
			Core.lf_log(radio_log_prefix + "radio connected to " + channel.channel_name)
			#print("connected users :", channel.connected_users)
			Core.lf_log(radio_log_prefix + channel.welcome_message)
