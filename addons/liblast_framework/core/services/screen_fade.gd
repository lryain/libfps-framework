## Core service that
class_name ScreenFade
extends CoreService

static var card: ColorRect

static var transition: Tween.TransitionType = Tween.TransitionType.TRANS_SINE

static var tween: Tween

enum Action {FADE_IN, FADE_OUT}

static var order_queue: Array[Order]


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


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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

#func _exit_tree() -> void:
	#pass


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
	Logger.log("Screen Fade: processing order")
	if order.change_color:
		Logger.log("Screen Fade: setting card color")
		_set_color(order.color)
	match order.action:
		Action.FADE_IN:
			Logger.log("Screen Fade: applying fade IN")
			await _fade_in(order.duration)
		Action.FADE_OUT:
			Logger.log("Screen Fade: applying fade OUT")
			await _fade_out(order.duration)

	if is_instance_valid(order.call_on_finished):
		Logger.log("Screen Fade: calling %s because the order finished" % str(order.call_on_finished))
		order.call_on_finished.call()


func _process_queue():
	for order in order_queue:
		if tween is Tween:
			if tween.is_running():
				Logger.log("Screen Fade: TWEEn IS RUNNING - waiting for it to finish")
				await tween.finished
			else:
				Logger.log("Screen Fade: TWEEn IS IDLE - carrying on")

		else:
			Logger.log("Screen Fade: TWEEn IS NULL - carrying on")

		Logger.log("Screen Fade: starting to process an order from the queue, and removing it ")
		order_queue.erase(order)
		await _process_order(order)
		#Logger.log("Screen Fade: removing completed order form the queue")
	# resume process
	set_process(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#Logger.log("Screen Fade: process")
	if not is_node_ready():
		#Logger.log("Screen Fade: NOT READY")
		return
	if not order_queue.is_empty():
		Logger.log("Screen Fade: PROCESSING QUEUE (%s)" % str(order_queue))
		set_process(false) # stop process
		_process_queue()
