## Generates a 128-bit UUID based on current time, local machine unique ID, a random number and the program elapsed time
@tool
class_name UUID
extends Resource

const UUID_SIZE_BYTES = 18

@export var uuid : PackedByteArray:
	set(value):
		if not uuid.is_empty():
			var backtrace =  str(Engine.capture_script_backtraces(true))
			push_warning("Overwriting an existing UUID %s to UUID %s.\
You should generate a new one or initialize passing an existing 128-bit value instead! Backtrace: %s" %\
				[self.to_string(), UUID.new(value).to_string(), backtrace])
		if value is not PackedByteArray:
			return
		if value.size() != UUID_SIZE_BYTES: # 128-bit
			return
		uuid = value


func _init(existing_uuid := PackedByteArray(), zero_out: bool = false):
	var uuid : PackedByteArray
	uuid.resize(UUID_SIZE_BYTES)

	if zero_out:
		uuid.fill(0)
		self.uuid = uuid
		return

	if not existing_uuid.size() == 0:
		existing_uuid.resize(UUID_SIZE_BYTES)
		assert(not existing_uuid.is_empty(), "Pre-generated UUID is empty")
		self.uuid = existing_uuid
		return

	var rnd = RandomNumberGenerator.new()
	rnd.randomize()
	uuid.encode_u32(0, str(rnd.randf()).hash())
	uuid.encode_u32(4, str(Time.get_ticks_usec()).hash())
	uuid.encode_u32(8, str(Time.get_date_string_from_system()).hash())
	uuid.encode_u32(12, str(Time.get_unix_time_from_system()).hash())
	uuid.encode_u16(16, OS.get_unique_id().hash())
	self.uuid = uuid


func _to_string() -> String:
	return "%02x%02x%02x%02x-%02x%02x%02x%02x-%02x%02x%02x%02x-%02x%02x%02x%02x-%02x%02x" %\
	[
		uuid[0], uuid[1], uuid[2], uuid[3],
		uuid[4], uuid[5], uuid[6], uuid[7],
		uuid[8], uuid[9], uuid[10], uuid[11],
		uuid[12], uuid[13], uuid[14], uuid[15],
		uuid[16], uuid[17],
	]


static func from_string(uuid_string: String) -> UUID:
	if str_to_var(uuid_string) == null:
		push_warning("UUID: passed string is null!")
		return null

	var segments = uuid_string.split('-', false, 5)
	var uuid : PackedByteArray
	uuid.resize(UUID_SIZE_BYTES)

	uuid.encode_u32(0, segments[0].hex_decode().decode_u32(0))
	uuid.encode_u32(4, segments[1].hex_decode().decode_u32(0))
	uuid.encode_u32(8, segments[2].hex_decode().decode_u32(0))
	uuid.encode_u32(12, segments[3].hex_decode().decode_u32(0))
	uuid.encode_u16(16, segments[4].hex_decode().decode_u16(0))

	var uuid_inst = UUID.new(uuid)

	assert(uuid_string == uuid_inst.to_string(), "UUID generated from string does not match the original!")
	#print("Successfully created UUID from string")

	return uuid_inst
