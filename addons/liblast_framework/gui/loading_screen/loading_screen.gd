extends CanvasLayer

@export var progress: float = 0:
	set = set_value

@onready var subviewport = $SubViewportContainer/SubViewport


func set_value(value):
	progress = value
	if value > 0:
		$ProgressBar.value = progress
		$ProgressBar.indeterminate = false
	else:
		$ProgressBar.indeterminate = true

## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
