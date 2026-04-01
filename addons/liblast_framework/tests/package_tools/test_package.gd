extends Control

var user_packages_path = "user://packages/"

var key: CryptoKey

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func pack_dependancies_recursively(packer: PCKPacker, resource_path: String) -> void:
	var dependancy_paths = ResourceLoader.get_dependencies(resource_path)
	if not dependancy_paths.is_empty():
		for dependancy_path in dependancy_paths:
			print("%s - packing dependancy: %s" % [resource_path, dependancy_path])
			packer.add_file(dependancy_path, dependancy_path)
			print("%s - checking sub-dependancies" % [dependancy_path])
			pack_dependancies_recursively(packer, dependancy_path)
	#print("%s - packing resource" % [resource_path])
	#packer.add_file(resource_path, resource_path)


func _on_button_pressed():
	var map_metadata = load("res://addons/liblast_framework/data/maps/drill_metadata.res") as ContentMetadata
	var metadata := LiblastPackage.LiblastPackageMetadata.new()
	var reference := LiblastPackage.LiblastPackageReference.new()
	reference.uuid = map_metadata.content_uuid
	reference.release_version = 1

	metadata.reference = reference

	metadata.authors = map_metadata.authors
	metadata.name = map_metadata.name
	metadata.description = map_metadata.description
	metadata.license = map_metadata.license
	metadata.first_release_unix_time_utc = Time.get_unix_time_from_system()
	metadata.minimum_liblast_version = Core.lf_version
	metadata.maximum_liblast_version = Core.lf_version

	var header = LiblastPackage.LiblastPackageHeader.new()
	header.is_compressed = $Save/Compress.button_pressed
	header.is_signed = $Save/Sign.button_pressed

	metadata.header = header
	
	DirAccess.make_dir_recursive_absolute(user_packages_path)
	
	var image = map_metadata.preview_image
	image.decompress()
	image.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	metadata.preview_image_webp_data = image.save_webp_to_buffer(true, 0.95)

	var package_filename_temp = "user://packages/".path_join("_temp_package_data.pck")
	var packer = PCKPacker.new()
	packer.pck_start(package_filename_temp)
	## PACKAGE CONTENTS
	var map_path = "res://addons/liblast_framework/data/maps/drill.tscn"
	packer.add_file("data/maps/drill_user.tscn", map_path)
	pack_dependancies_recursively(packer, map_path)
	var err
	err = packer.flush(true)
	print("Finished creating PCK temp file with status ", error_string(err))


	var pack_data = FileAccess.get_file_as_bytes(package_filename_temp)

	
	
	var diraccess = DirAccess.open(user_packages_path)
	diraccess.remove(package_filename_temp)
#	var data : PackedByteArray
#	data.resize(4)
#	data.append_array("$$$$".to_ascii_buffer())

	key = CryptoKey.new()
	err = key.load("user://local_user.key")
	print("Loaded crypto key with result ", error_string(err))
	assert(err == OK, "Error loading crypto key for signing")
	
	LiblastPackage.save_to_file(user_packages_path.path_join("test_package"), metadata, pack_data, key)


func _on_load_pressed():
	key = CryptoKey.new()
	var err = key.load("user://local_user.key")
	print("Loaded crypto key with result ", error_string(err))
	assert(err == OK, "Error loading crypto key for signing")
	var metadata = LiblastPackage.load_metadata_from_file(user_packages_path.path_join("test_package." + ("lpkz" if $Save/Compress.button_pressed else "lpck")), key)
	print("Read Liblast Package Metadata: ")
	$MetadataLabel.text = var_to_str(metadata)

	if not metadata is LiblastPackage.LiblastPackageMetadata:
		print("Error ", error_string(metadata))
		return

	var texture = ImageTexture.create_from_image(LiblastPackage.get_preview_image_from_metadata(metadata))
	$Load/TextureRect.texture = texture

	LiblastPackage.load_data_from_file(user_packages_path.path_join("test_package." + ("lpkz" if $Save/Compress.button_pressed else "lpck")), metadata)
	
	MapDiscovery.discover_maps()
	


func _on_create_rsa_key_pressed():
	var crypto = Crypto.new()
	key = crypto.generate_rsa(4096)
	var err = key.save("user://local_user.key")
	print("Saved crypto key with result ", error_string(err))
	assert(err == OK, "Error saving crypto key for signing")
	err = key.save("user://local_user.pub", true)
	print("Saved crypto .pub key with result ", error_string(err))
	assert(err == OK, "Error saving crypto .pub key for signing")


func _on_load_rsa_key_pressed():
	key = CryptoKey.new()
	var err = key.load("user://local_user.key")
	print("Loaded crypto key with result ", error_string(err))
	assert(err == OK, "Error loading crypto key for signing")
