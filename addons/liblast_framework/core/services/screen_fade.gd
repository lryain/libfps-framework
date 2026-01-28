## Core service that provides asynchronous full-screen transition animations
class_name ScreenFade
extends CoreService

signal queue_cleared
var _queue_cleared_emitted: bool = false

static var card: ColorRect

static var transition: Tween.TransitionType = Tween.TransitionType.TRANS_SINE

static var tween: Tween

enum Action {FADE_IN, FADE_OUT, FADE_COLOR, SET_COLOR, PAUSE}

var past_orders: Array[Order]

static var order_queue: Array[Order]

@export var debug_label: RichTextLabel

var debug_cvr: CVarRef
var debug: bool:
	set = _set_debug


func _set_debug(value: bool):
	debug = value
	debug_label.visible = debug
	if is_instance_valid(card):
		# debug mode changes transparency
		card.self_modulate.a = 0.85 if debug else 1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	debug_cvr = CVarRef.new("debug.screen_fade", null, false)
	debug_cvr.link_property(self, &"debug")

	if not debug_cvr.is_ready:
		await debug_cvr.ready

	debug_label.visible = debug

	card = get_node_or_null("Card")
	assert(is_instance_valid(card), "ScreenFade: ready - Card is " + str(card))
	card.color = Color.BLACK
	card.modulate.a = 1
	tween = create_tween()
	tween.pause()
	card.visible = false
	super()

	process_mode = Node.PROCESS_MODE_ALWAYS

	set_process(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if debug:
		_update_debug_label()
	if not is_node_ready():
		return
	if not order_queue.is_empty():
		_queue_cleared_emitted = false
		if debug:
			Log.log("Screen Fade: PROCESSING QUEUE (%s)" % str(order_queue))
		set_process(false) # stop process
		_process_queue()
	elif not _queue_cleared_emitted:
		_queue_cleared_emitted = true
		queue_cleared.emit()


func _debug_push_order(order: Order, bold: bool = false):
	if bold:
		debug_label.push_bold()
	debug_label.add_text(str(Action.keys()[order.action]))
	if bold:
		debug_label.pop()
	if order.change_color:
		debug_label.push_color(order.color)
		debug_label.add_text(" █ ")
		debug_label.pop()
	debug_label.add_text("(%0.2f seconds)" % order.duration)
	if not str(order.call_on_finished).contains("anonymous lambda"):
		debug_label.add_text(" → %s" % str(order.call_on_finished))
	if order.description:
		debug_label.push_italics()
		debug_label.add_text(" \"%s\"" % order.description)
		debug_label.pop()
	debug_label.newline()


func _update_debug_label() -> void:
	debug_label.clear()
	debug_label.push_bold()
	debug_label.add_text("ScreenFade debug")
	debug_label.pop_context()
	debug_label.newline()
	var is_running
	if is_instance_valid(tween):
		is_running = tween.is_valid()
	else:
		is_running = false
	debug_label.append_text("Tween: " +\
			"[color=" + ("40ff40]running" if is_running else "ff4040]dead") +\
			"[/color]")

	debug_label.newline()
	debug_label.push_italics()

	if past_orders.is_empty():
		debug_label.add_text("no past orders")
		debug_label.newline()
	else:
		debug_label.add_text("past orders (%d item%s):" % [past_orders.size(), "" if past_orders.size() == 1 else "s"] )
		debug_label.pop_context()
		debug_label.push_list(0,RichTextLabel.LIST_NUMBERS, false)
		for order in past_orders:
			_debug_push_order(order)
		debug_label.pop_all()

	if order_queue.is_empty():
		debug_label.add_text("queue is empty")
		return


	debug_label.add_text("QUEUE (%d item%s):" % [order_queue.size(), "" if order_queue.size() == 1 else "s"] )
	#debug_label.pop_context()
	debug_label.push_list(0,RichTextLabel.LIST_NUMBERS, false)
	for order in order_queue:
		_debug_push_order(order, order_queue.find(order) == 0)
	debug_label.pop_all()


func _init_tween() -> void:
	assert(is_instance_valid(tween), "ScreenFade: init_tween - the tween has to be spawned outside of a static function!")
	if tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)


static func clear_queue():
	order_queue.clear()


static func fade_in(duration: float = 1, color: Color = Color.BLACK, call_on_finished: Callable = func(): pass, description: String = ""):
	var order = Order.new(Action.FADE_IN, duration, color, call_on_finished, description)
	order_queue.append(order)
	return order


static func fade_out(duration: float = 1, color: Color = Color.BLACK, call_on_finished: Callable = func(): pass,  description: String = ""):
	var order = Order.new(Action.FADE_OUT, duration, color, call_on_finished, description)
	order_queue.append(order)
	return order


static func fade_color(color: Color, duration: float = 1, call_on_finished: Callable = func(): pass, description: String = ""):
	var order = Order.new(Action.FADE_COLOR, duration, color, call_on_finished, description)
	order_queue.append(order)
	return order


static func set_color(color: Color, description: String = ""):
	var order = Order.new(Action.SET_COLOR, 0, color, func(): pass,  description)
	order_queue.append(order)
	return order


static func pause(duration: float, description: String = ""):
	var order = Order.new(Action.PAUSE, duration, Color.BLACK, func(): pass,  description)
	order_queue.append(order)
	return order


func _fade_in(duration: float = 1):
	_init_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(card, "modulate", Color(1, 1, 1, 0), duration).\
			set_ease(Tween.EASE_IN_OUT).set_trans(transition)
	tween.parallel()

	# fade in synchronic and ambient sounds
	var sfx_bus_idx = AudioServer.get_bus_index("SFX")
	tween.tween_method(func(x): AudioServer.set_bus_volume_db(sfx_bus_idx, x), -60, 0, duration).\
			set_ease(Tween.EASE_OUT).set_trans(transition)
	tween.play()
	await tween.finished
	card.hide()


func _fade_out(duration: float = 1):
	card.show()
	_init_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(card, "modulate", Color(1, 1, 1, 1), duration).\
			set_ease(Tween.EASE_IN).set_trans(transition)
	tween.parallel()

	# fade out synchronic and ambient sounds
	var sfx_bus_idx = AudioServer.get_bus_index("SFX")
	tween.tween_method(func(x): AudioServer.set_bus_volume_db(sfx_bus_idx, x), 0, -60, duration).\
			set_ease(Tween.EASE_IN_OUT).set_trans(transition)
	tween.play()
	await tween.finished


func _fade_color(to_color: Color, duration: float = 1):
	card.show()
	_init_tween()
	tween.tween_property(card, "color", Color(to_color), duration).\
			set_ease(Tween.EASE_IN_OUT).set_trans(transition).from_current()
	tween.play()
	await tween.finished


func _set_color(color: Color):
	card.color = color


func _pause(duration: float):
	_init_tween()
	tween.tween_interval(duration)
	tween.play()
	await tween.finished


func _process_order(order: Order):
	if debug:
		Log.log("Screen Fade: processing order")
	if order.change_color:
		if debug:
			Log.log("Screen Fade: setting card color")
		_set_color(order.color)
	match order.action:
		Action.FADE_IN:
			if debug:
				Log.log("Screen Fade: applying fade IN")
			await _fade_in(order.duration)
			order.is_finished = true
			order.finished.emit()
		Action.FADE_OUT:
			if debug:
				Log.log("Screen Fade: applying fade OUT")
			await _fade_out(order.duration)
			order.is_finished = true
			order.finished.emit()
		Action.FADE_COLOR:
			if debug:
				Log.log("Screen Fade: applying fade COLOR")
			await _fade_color(order.color, order.duration)
			order.is_finished = true
			order.finished.emit()
		Action.SET_COLOR:
			if debug:
				Log.log("Screen Fade: applying SET color")
			_set_color(order.color)
			order.is_finished = true
			order.finished.emit()
		Action.PAUSE:
			if debug:
				Log.log("Screen Fade: applying PAUSE")
			await _pause(order.duration)
			order.is_finished = true
			order.finished.emit()
	if order.call_on_finished.is_valid():
		if debug:
			Log.log("Screen Fade: calling %s because the order finished" % str(order.call_on_finished))
		order.call_on_finished.call()


func _process_queue():
	for order in order_queue:
		if tween is Tween:
			if tween.is_running():
				if debug:
					Log.log("Screen Fade: TWEEN IS RUNNING - waiting for it to finish")
				await tween.finished
			else:
				if debug:
					Log.log("Screen Fade: TWEEN IS IDLE - carrying on")

		else:
			if debug:
				Log.log("Screen Fade: TWEEN IS NULL - carrying on")

		if debug:
			Log.log("Screen Fade: starting to process an order from the queue, and removing it ")
		order_queue.erase(order)
		past_orders.append(order)
		await _process_order(order)
	# resume process
	set_process(true)


## IN-Line classes


class Order:
	var action: Action
	var duration: float
	var change_color: bool
	var color: Color
	var call_on_finished: Callable
	var is_finished: bool
	var description: String

	signal finished

	func _init(_action: Action, _duration: float, _color: Color, _call_on_finished: Callable, _description: String):
		action = _action
		duration = _duration
		color = _color
		if color:
			change_color = true
		if _call_on_finished:
			call_on_finished = _call_on_finished
		if _description:
			description = _description
