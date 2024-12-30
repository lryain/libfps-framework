extends Control



#Array[GameServerProfile?]
var example_server = [
	"libla.st:8181",
	"Liblast Dev Server",
	"Test Mode",
	"Test Map",
	"45ms",
	"0/10",
] 

var example_server_2 = [
	"myserver.com:8181",
	"Community Server",
	"Test Mode",
	"Test Map",
	"103ms",
	"0/10",
] 

# empty fields (null) will be filled out with empty_cell_string
# if the array is incomplete, it will again use empty cells
var example_server_3 = [
	"123.234.12.34:8181",
	"Private Server",
	null,
	"My Map"
] 


func _ready():
	list_servers()

func list_servers():

	%Table.add_row(example_server)
	%Table.add_row(example_server_2)
	%Table.add_row(example_server_3)
	%Table.CLICK_ROW.connect(connect_to_server)
		
func connect_to_server(details):
	#Commands.add_command(PackedByteArray(),"play", Core.LFPermissionFlags.LFP_SERVER_WRITE)
	#??????????????????????
	
	# grab host data and connect to it..
	print("connecting to " + str(details[0]))
	pass 
	
	
	
