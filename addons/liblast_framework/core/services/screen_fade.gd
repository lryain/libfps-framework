## Core service that provides asynchronous full-screen transition animations
class_name ScreenFade
extends CoreService

static var card: ColorRect

static var transition: Tween.TransitionType = Tween.TransitionType.TRANS_SINE

static var tween: Tween

enum Action {FADE_IN, FADE_OUT}

static var order_queue: Array[Order]

@export var debug_label: RichTextLabel

var debug_cvr: CVarRef
var debug: bool:
	set = _set_debug


func _set_debug(value: bool):
	debug = value
	debug_label.visible = debug
	if is_instance_valid(card):
		card.self_modulate.a = 0.5 if debug else 1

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

	set_process(true)

	#await get_tree().process_frame
	# initial fade in
	#_fade_in()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if debug:
		_update_debug_label()
	#Logger.log("Screen Fade: process")
	if not is_node_ready():
		#Logger.log("Screen Fade: NOT READY")
		return
	if not order_queue.is_empty():
		if debug:
			Logger.log("Screen Fade: PROCESSING QUEUE (%s)" % str(order_queue))
		set_process(false) # stop process
		_process_queue()

#func _exit_tree() -> void:
	#pass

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
	if order_queue.is_empty():
		debug_label.add_text("queue is empty")
		return

	debug_label.add_text("queue (%d item%s):" % [order_queue.size(), "" if order_queue.size() == 1 else "s"] )
	debug_label.pop_context()
	debug_label.push_list(0,RichTextLabel.LIST_NUMBERS, false)
	for order in order_queue:
		debug_label.add_text(str(Action.keys()[order.action]))
		if order.change_color:
			debug_label.push_color(order.color)
			debug_label.add_text(" █ ")
			debug_label.pop()
		debug_label.add_text("(%0.2f seconds)" % order.duration)
		#debug_label.push_cell()
		debug_label.newline()


func _init_tween() -> void:
	assert(is_instance_valid(tween), "ScreenFade: init_tween - the tween has to be spawned outside of a static function!")
	if tween.is_running():
		tween.kill()
	tween = create_tween()


static func clear_queue():
	order_queue.clear()


static func fade_in(duration: float = 1, color: Color = Color.BLACK, call_on_finished: Callable = func(): pass):
	var order = Order.new(Action.FADE_IN, duration, color, call_on_finished)
	order_queue.append(order)


static func fade_out(duration: float = 1, color: Color = Color.BLACK, call_on_finished: Callable = func(): pass):
	var order = Order.new(Action.FADE_OUT, duration, color, call_on_finished)
	order_queue.append(order)


func _fade_in(duration: float = 1):
	_init_tween()
	tween.tween_property(card, "modulate", Color(1, 1, 1, 0), duration).\
			set_ease(Tween.EASE_OUT).set_trans(transition)
	tween.play()
	await tween.finished
	card.hide()


func _fade_out(duration: float = 1):
	card.show()
	_init_tween()
	tween.tween_property(card, "modulate", Color(1, 1, 1, 1), duration).\
			set_ease(Tween.EASE_IN).set_trans(transition)
	tween.play()
	await tween.finished


static func _set_color(color: Color):
	card.color = color


func _process_order(order: Order):
	if debug:
		Logger.log("Screen Fade: processing order")
	if order.change_color:
		if debug:
			Logger.log("Screen Fade: setting card color")
		_set_color(order.color)
	match order.action:
		Action.FADE_IN:
			if debug:
				Logger.log("Screen Fade: applying fade IN")
			await _fade_in(order.duration)
		Action.FADE_OUT:
			if debug:
				Logger.log("Screen Fade: applying fade OUT")
			await _fade_out(order.duration)

	if is_instance_valid(order.call_on_finished):
		if debug:
			Logger.log("Screen Fade: calling %s because the order finished" % str(order.call_on_finished))
		order.call_on_finished.call()


func _process_queue():
	for order in order_queue:
		if tween is Tween:
			if tween.is_running():
				if debug:
					Logger.log("Screen Fade: TWEEn IS RUNNING - waiting for it to finish")
				await tween.finished
			else:
				if debug:
					Logger.log("Screen Fade: TWEEn IS IDLE - carrying on")

		else:
			if debug:
				Logger.log("Screen Fade: TWEEn IS NULL - carrying on")

		if debug:
			Logger.log("Screen Fade: starting to process an order from the queue, and removing it ")
		order_queue.erase(order)
		await _process_order(order)
		#Logger.log("Screen Fade: removing completed order form the queue")
	# resume process
	set_process(true)



## IN-Line classes


class Order:
	var action: Action
	var duration: float
	var change_color: bool
	var color: Color
	var call_on_finished: Callable

	func _init(_action: Action, _duration: float, _color: Color, _call_on_finished: Callable):
		action = _action
		duration = _duration
		color = _color
		if color:
			change_color = true
		if _call_on_finished:
			call_on_finished = _call_on_finished
