extends CanvasLayer

@export var progress: float = -1:
	set = _set_progress

var _max_progress_since_last_stage_change: float = 0

@onready var subviewport = $SubViewportContainer/SubViewport

var loading_stage: int = 0:
	set = _set_loading_stage

@export var loading_stages_colors: Array[Color]


func _set_progress(value):
	progress = value
	_max_progress_since_last_stage_change = max(_max_progress_since_last_stage_change, value)

	if value >= 0:
		$ProgressBar.value = _max_progress_since_last_stage_change
		$ProgressBar.indeterminate = false
	else:
		$ProgressBar.indeterminate = true


func _set_loading_stage(value):
	loading_stage = value
	_set_progress_bar_color_from_stage()


func increment_loading_stage():
	loading_stage += 1
	_max_progress_since_last_stage_change = -1


func _set_progress_bar_color_from_stage():
	$ProgressBar.modulate = loading_stages_colors[loading_stage]


## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
