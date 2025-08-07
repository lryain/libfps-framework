## BitPacker64 is a helper class to allow maximizing the network data throughput by using only as many bits as needed.
## The class has a 64-bit buffer (a standard 8-byte integer) and can encode and decode unsigned integer values of arbitrary length and offsets in bits.
## Written by unfa for Liblast Framework, 2025, licensed under MIT

class_name BitPacker64
extends RefCounted

const LENGTH_BYTES = 8
const LENGTH_BITS = 64
var _buf : int ## The 64-bit buffer
var debug : bool = false ## can enable debug prints to help analyze what's going on internally
var _mask : int ## temporary encoding or decoding bitmask (avoids allocating memory in methods)
var _temp : int ## temporary value buffer used for decoding and encoding (avoids allocating memory in methods)


func _init():
	_buf = 0 # initialize the buffer


## takes an unsigned integer, clamps it to given bit-length and writes the bits to the buffer
func encode(value: int, bit_length : int, bit_offset: int):
	if (bit_length + bit_offset) > LENGTH_BITS:
		push_error("BitPacker64 can't encode a %d-bit long value at offset %d, because that would truncate data" % [LENGTH_BITS, bit_length, bit_offset])
		return
	_mask = ((1 << bit_length) - 1) << bit_offset
	if debug:
		print("Encode bitmask: ", _binary_string_from_int(_mask))
	_temp = clampi(value, 0, 1 << bit_length)
	_buf = _buf | (_temp << bit_offset)


## reads bits from the buffer and returns an unsigned integer
func decode(bit_length: int, bit_offset : int) -> int:
	_mask = ((1 << bit_length) - 1) << bit_offset
	if debug:
		print("Decode bitmask: ", _binary_string_from_int(_mask))
	_temp = (_buf & _mask) >> bit_offset
	return clampi(_temp, 0, 1 << bit_length)


func _to_string() -> String:
	return _binary_string_from_int(_buf)


func _binary_string_from_int(number: int) -> String:
	return String.num_uint64(number, 2).lpad(64,"0")
