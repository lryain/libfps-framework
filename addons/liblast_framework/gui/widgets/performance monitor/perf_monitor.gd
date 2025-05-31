class_name PerformanceMonitor
extends Node

@export var _label: Label
@export var _graph: Graph

var _perf_data: Array[float]
var _last_perf_update_time: float
var _perf_update_time_interval: float = 1.0 / 60
var _perf_max_datapoints: int = 128

var _text: String

var _enabled: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_update()
	var tween = create_tween()
	tween.tween_interval(1)
	tween.set_loops(0)
	tween.loop_finished.connect(_update.unbind(1))
	tween.play()


func _update() -> void:
	#_text = "[b]FPS: %d[/b]" % [Performance.get_monitor(Performance.TIME_FPS)]
	_text = "Process: %2.2f ms" % (float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0)
	_text += "\nPhysics process: %2.2f ms" % (float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)
	_text += "\nNavigation: %2.2f ms" % (float(Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS)) * 1000.0)
	_text += "\nAudio latency: %2.2f ms" % (float(Performance.get_monitor(Performance.AUDIO_OUTPUT_LATENCY)) * 1000.0)
	_text += "\nStatic memory: %d MB" % (float(Performance.get_monitor(Performance.MEMORY_STATIC)) / int( 1024 * 1024))
	_text += "\nStatic memory max: %d MB" % (float(Performance.get_monitor(Performance.MEMORY_STATIC_MAX)) / int( 1024 * 1024))
	_text += "\nObjects: %2.3f k" % (float(Performance.get_monitor(Performance.OBJECT_COUNT) / 1000.0))
	_text += "\nNodes: %2.3f k" % (float(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) / 1000.0))
	_text += "\nOrphanned nodes: %2.3f k" % (float(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) / 1000.0))
	_text += "\nDrawn objects: %2.3f k" % (float(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME) / 1000.0))
	_text += "\nDraw calls: %2.3f k" % (float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME) / 1000.0))
	_text += "\nGPU memory total: %d MB" % (float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / int( 1024 * 1024))
	_text += "\nGPU memory (render buffer): %d MB" % (float(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)) / int( 1024 * 1024))
	_text += "\nGPU memory (textures): %d MB" % (float(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)) / int( 1024 * 1024))

	_label.text = _text


func _process(delta: float) -> void:
	if !_enabled:
		return

	var time_elapsed := float(Time.get_ticks_msec()) / 1000.0

	if time_elapsed - _last_perf_update_time >= _perf_update_time_interval:
		_last_perf_update_time = time_elapsed
		if _perf_data.size() >= _perf_max_datapoints:
			_perf_data.pop_front()
		_perf_data.push_back(1.0 / delta)

	_graph.draw_graph(_perf_data)
