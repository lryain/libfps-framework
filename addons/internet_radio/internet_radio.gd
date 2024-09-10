extends HTTPRequest
class_name InternetRadio

var headers = PackedStringArray([
	"Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8",
	"Accept-Encoding: gzip, deflate, br, zstd",
	"Accept-Language: en-GB,en;q=0.7",
	"Cache-Control: max-age=0",
	"Connection: keep-alive",
	"Sec-Fetch-Dest: document",
	"Sec-Fetch-Mode: navigate",
	"Sec-Fetch-Site: cross-site",
	"Sec-Fetch-User: ?1",
	"Sec-GPC: 1",
	"Upgrade-Insecure-Requests: 1",
	"User-Agent: Godot/4.1.0",
	"sec-ch-ua-mobile: ?0",
	'sec-ch-ua-platform: "Windows"'
])
@export var player : AudioStreamPlayer3D
@export var progress : ProgressBar
@export var label : Label
@export var stream_url = ""
var client = HTTPClient.new()
var is_connected = false
var is_reading = false
var stream = AudioStreamMP3.new()
var initial_buffer = 1024 * 16

var buffer_max_size = 1024 * 128

var playback_position = 0

var scheme = ""
var host = ""
var path = ""
var port = 0

var is_playing = false

var last_status = -1  # Add this line to track the last status

func parse_url(url: String) -> Dictionary:
	var result = {}
	
	# Regular expression to parse the URL
	var url_regex = r"^(https?)://([A-Za-z0-9.-]+)(?::(\d+))?(.*)$"
	var regex = RegEx.new()
	regex.compile(url_regex)
	var result_match = regex.search(url)

	if result_match:
		scheme = result_match.get_string(1)
		host = result_match.get_string(2)
		port = result_match.get_string(3)
		path = result_match.get_string(4)

		# Set the default port if it's not included in the URL
		if port == "":
			if scheme == "https":
				port = 443
			elif scheme == "http":
				port = 80

		# Ensure the path is valid
		if path == "":
			path = "/"


	else:
		print("Invalid URL format")

	return result

func _ready():
	player.connect("finished", stream_ended)
	player.stream = stream
	parse_url(stream_url)  # Add this line
	connect_to_stream()

func stream_ended():
	print("BUFFERING! STREAM LOADING")
	print("BUFFER SIZE: ", stream.data.size())
	if is_connected:
		print("PLAYBACK:", playback_position)
		player.seek(playback_position)
		player.play()

func _process(delta):
	
	progress.value = playback_position
	
	label.text = str(
				"downloaded:   ",
				stream.data.size(),
				"\n",
				int(playback_position),
				"/",
				int(stream.get_length()/2)
				)
	
	if not is_connected:
		var status = client.get_status()
		
		if status != last_status:
			print("WEB RADIO\t", _status_to_string(status))
			last_status = status
		
		match status:
			HTTPClient.STATUS_DISCONNECTED:
				connect_to_stream()
			HTTPClient.STATUS_CONNECTED:
				send_request()
			HTTPClient.STATUS_BODY:
				is_connected = true
				is_reading = true
			HTTPClient.STATUS_CANT_CONNECT, HTTPClient.STATUS_CONNECTION_ERROR:
				print("Connection failed. Retrying in 5 seconds...")
				await get_tree().create_timer(5.0).timeout
				connect_to_stream()
			_:
				if status != HTTPClient.STATUS_CONNECTING and status != HTTPClient.STATUS_REQUESTING:
					print("Unexpected status. Retrying connection...")
					connect_to_stream()
	elif is_reading:
		read_body()
	
	# Check if the playback position has reached the end of the stream

	
	client.poll()

func connect_to_stream():
	var err = client.connect_to_host(host, port)  # Use HTTPS
	if err != OK:
		push_error("Failed to connect to host: " + str(err))

func send_request():
	var err = client.request(HTTPClient.METHOD_GET, path, headers)
	if err != OK:
		push_error("Failed to send request: " + str(err))
	else:
		print("Request sent successfully")

func read_body():
	if client.get_status() == HTTPClient.STATUS_BODY:
		var chunk = client.read_response_body_chunk()
		
		if stream.data.size() > buffer_max_size:
			stream.data == var_to_bytes(null)
		playback_position = player.get_playback_position()
		if chunk.size() > 0:
			#print("chunk: ", chunk.size())
			
		
			
			
			
			
			stream.data += chunk
			progress.max_value = player.stream.get_length()/2
			#else:
				#player.play()
		if stream.data.size() > initial_buffer:
			if player.playing:
				pass
			else:
				player.play()
		else:
			pass
			#print("No data in chunk")
	else:
		is_reading = false
		is_connected = false
		print("Finished reading or connection closed. Reconnecting...")
		connect_to_stream()

# Add this helper function to convert status codes to strings
func _status_to_string(status):
	match status:
		HTTPClient.STATUS_DISCONNECTED: return "DISCONNECTED"
		HTTPClient.STATUS_RESOLVING: return "RESOLVING"
		HTTPClient.STATUS_CANT_RESOLVE: return "CANT_RESOLVE"
		HTTPClient.STATUS_CONNECTING: return "CONNECTING"
		HTTPClient.STATUS_CANT_CONNECT: return "CANT_CONNECT"
		HTTPClient.STATUS_CONNECTED: return "CONNECTED"
		HTTPClient.STATUS_REQUESTING: return "REQUESTING"
		HTTPClient.STATUS_BODY: return "STREAMING " + str(host)
		HTTPClient.STATUS_CONNECTION_ERROR: return "CONNECTION_ERROR"
		HTTPClient.STATUS_TLS_HANDSHAKE_ERROR: return "TLS_HANDSHAKE_ERROR"
		_: return "UNKNOWN"
