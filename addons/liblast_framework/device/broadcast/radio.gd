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
	print("RADIO online.")
	print("RADIO ID:", id,  " owner ", str(owner.name))
	print("RADIO connecting....")
	print("RADIO trying map :", str(owner.owner.name))
	
	if owner.owner is Map:
		var map = owner.owner
		connected_channels.append(map.global_radio)
		var global = map.global_radio as RadioChannel 
		
		
		global.broadcast_log
		
		
	if connected_channels.size() == 0:
		print("RADIO no channels connected..")
	else:
		for channel in connected_channels:
			print("RADIO connected to ", channel.channel_name)
			#print("connected users :", channel.connected_users)
			print(channel.welcome_message)
