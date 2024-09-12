extends HTTPRequest
class_name InternetRadio

var headers = PackedStringArray([
	"Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8",
	"Accept-Encoding: gzip, deflate, br, zstd",
	"Accept-Language: en-GB,en;q=0.7",
	"Cache-Control: max-age=0",
	"Connection: keep-alive",
	"Host: us3.internet-radio.com",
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

var stream_url = "https://us3.internet-radio.com/proxy/brandootr?mp=/stream"
var client = HTTPClient.new()
var is_connected = false
var is_reading = false
var stream = AudioStreamMP3.new()

var is_playing = false

func _ready():
	player.stream = stream
	connect_to_stream()

func _process(delta):
	if not is_connected:
		var status = client.get_status()
		print("Current status: ", status, " (", _status_to_string(status), ")")
		
		match status:
			HTTPClient.STATUS_DISCONNECTED:
				print("Disconnected. Attempting to connect...")
				connect_to_stream()
			HTTPClient.STATUS_CONNECTING:
				print("Still connecting...")
			HTTPClient.STATUS_CONNECTED:
				print("Connected! Sending request...")
				send_request()
			HTTPClient.STATUS_REQUESTING:
				print("Request in progress...")
			HTTPClient.STATUS_BODY:
				print("Received body. Starting to read...")
				is_connected = true
				is_reading = true
			HTTPClient.STATUS_CANT_CONNECT, HTTPClient.STATUS_CONNECTION_ERROR:
				print("Connection failed. Retrying in 5 seconds...")
				await get_tree().create_timer(5.0).timeout
				connect_to_stream()
			_:
				print("Unexpected status. Retrying connection...")
				connect_to_stream()
	elif is_reading:
		read_body()
	
	client.poll()

func connect_to_stream():
	var err = client.connect_to_host("us3.internet-radio.com", 443)  # Use HTTPS
	if err != OK:
		push_error("Failed to connect to host: " + str(err))

func send_request():
	var err = client.request(HTTPClient.METHOD_GET, "/proxy/brandootr?mp=/stream", headers)
	if err != OK:
		push_error("Failed to send request: " + str(err))
	else:
		print("Request sent successfully")

func read_body():
	if client.get_status() == HTTPClient.STATUS_BODY:
		var chunk = client.read_response_body_chunk()
		if chunk.size() > 0:
			stream.data += chunk
			print("Received chunk size: ", chunk.size())
			if is_playing:
				if player.playing:
					pass
				else:
					player.play()
			else:
				is_playing = true
				player.play()
		else:
			print("No data in chunk")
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
		HTTPClient.STATUS_BODY: return "BODY"
		HTTPClient.STATUS_CONNECTION_ERROR: return "CONNECTION_ERROR"
		HTTPClient.STATUS_TLS_HANDSHAKE_ERROR: return "TLS_HANDSHAKE_ERROR"
		_: return "UNKNOWN"
