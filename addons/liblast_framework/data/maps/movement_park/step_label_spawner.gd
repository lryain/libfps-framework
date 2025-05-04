@tool
extends Node3D

@export var source_label: Label3D
@export var label_count: int
@export var rotation_increment: float
@export var height_increment: float
@export var angle_increment: int
@export var inner_ring_y_offset: Curve


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update()


func update() -> void:
	source_label.hide()

	for child in get_children():
		child.queue_free()

	await get_tree().process_frame


	var height = 0.25 # base height
	var angle = 15 # base angle
	for i in range(0, label_count):
		var label: Label3D = source_label.duplicate()
		add_child(label)
		label.name = "StepLabel%02d" % i
		label.text = label.text % [height_increment * i + height, angle_increment * i + angle]
		label.rotate_y(- deg_to_rad(rotation_increment * i))
		var label_inner = label.duplicate()
		label_inner.name = "StepLabelInner%02d" % i
		label_inner.offset.y = inner_ring_y_offset.sample(float(i)/float(label_count))
		label_inner.translate(Vector3.FORWARD * height)
		add_child(label_inner)
		label.translate(Vector3.BACK * (height_increment * i))
		label.show()
		label_inner.show()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
