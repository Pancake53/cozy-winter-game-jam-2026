class_name Subtitles extends Control

@onready var label: Label = %Label
@onready var timer: Timer = %Timer

var playing : bool = false
var skippable : bool = true
var mouse
var subtitle_queue : Array[Dictionary] = []

signal on_subtitle_finished(text)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL # -> focused so it gets space input at all times


func play_subtitles(text: String, duration : float = 5.0, await_finish : bool = false) -> void:
	subtitle_queue.append({
		'text' : text,
		'duration' : duration,
		'await_finish' : await_finish,
	})
	
	if not playing:
		await play_queue()
	else:
		await on_subtitle_finished
		

func play_queue() -> void:
	playing = true
	toggle_mouse_input(!skippable)
	
	while not subtitle_queue.is_empty():
		var dict : Dictionary = subtitle_queue.pop_front()
		var text : String = dict['text']
		var duration : float = dict['duration']
		var await_finish : bool = dict['await_finish']
		
		var tween_fade_in = create_tween()
		tween_fade_in.tween_property(
			self, 'modulate:a',
			1.0, .3
		)
		label.text = text
		
		await tween_fade_in.finished
		timer.start(duration)
		await timer.timeout
		
		var tween_fade_out = create_tween()
		tween_fade_out.tween_property(
			self, 'modulate:a',
			0.0, .3
		)
		
		await tween_fade_out.finished
		
		if await_finish:
			on_subtitle_finished.emit(text)
	
	toggle_mouse_input(false)
	playing = false

func _unhandled_input(event: InputEvent) -> void:
	if !playing or !skippable:
		return
	
	if event.is_action_pressed("skip_dialogue"):
		accept_event()
		print_debug('Subtitles handling input: SPACE')
		handle_skip()

	if event.is_action_pressed('mouse_left'):
		accept_event()
		print_debug('Subtitles handling input: MOUSE LEFT')
		handle_skip()
		
func _gui_input(event: InputEvent) -> void:
	if !playing or !skippable:
		return
	
	if event.is_action_pressed("skip_dialogue"):
		accept_event()
		print_debug('Subtitles handling input: SPACE')
		handle_skip()

	if event.is_action_pressed('mouse_left'):
		accept_event()
		print_debug('Subtitles handling input: MOUSE LEFT')
		handle_skip()


func handle_skip() -> void:
	if timer.time_left:
		timer.stop()
		timer.timeout.emit()

func toggle_mouse_input(toggle : bool) -> void:
	if toggle:
		mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
