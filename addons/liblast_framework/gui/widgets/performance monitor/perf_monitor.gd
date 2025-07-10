class_name PerformanceMonitor
extends Node

@export var _label: Label
@export var _graph: Graph

var _perf_data: Array[float]
var _last_perf_update_time: float
var _perf_update_time_interval: float = 1.0 / 60
var _perf_max_datapoints: int = 128

var _perf_tween: Tween

var _text: String

var enabled: bool:
	set = _set_enabled
var enabled_cvr: CVarRef


func _ready() -> void:
	enabled_cvr = CVarRef.new("debug.performance_monitor", null, false)
	enabled_cvr.link_property(self, &"enabled")
	self.visible = enabled
	process_mode = Node.PROCESS_MODE_ALWAYS


func _set_enabled(value: bool):
	if enabled == value:
		return
	enabled = value
	self.visible = enabled


func _process(delta: float) -> void:
	if !enabled:
		return

	var time_elapsed := float(Time.get_ticks_msec()) / 1000.0

	if time_elapsed - _last_perf_update_time >= _perf_update_time_interval:
		_last_perf_update_time = time_elapsed
		if _perf_data.size() >= _perf_max_datapoints:
			_perf_data.pop_front()
		_perf_data.push_back(1.0 / delta)

	_graph.draw_graph(_perf_data)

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
