class_name Subtitles extends Control

@onready var label: Label = %Label
@onready var timer: Timer = %Timer

var playing : bool = false
var skippable : bool = true
var mouse
var subtitle_queue : Array[Dictionary] = []
var tween_fade_in : Tween
var tween_fade_out : Tween

signal on_subtitle_finished(text)

func _ready() -> void:
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL # -> focused so it gets space input at all times


func play_subtitles(text: String, duration : float = 5.0, await_finish : bool = false) -> void:
	subtitle_queue.append({
		'text' : text,
		'duration' : duration,
	})
	
	if not playing:
		play_queue()
	
	if await_finish:
		while true:
			var finished_text = await on_subtitle_finished
			if finished_text == text:
				break
	

func play_queue() -> void:
	playing = true
	toggle_mouse_input(!skippable)
	
	while not subtitle_queue.is_empty():
		var dict : Dictionary = subtitle_queue.pop_front()
		var text : String = dict['text']
		var duration : float = dict['duration']
		
		tween_fade_in = create_tween()
		tween_fade_in.tween_property(
			self, 'modulate:a',
			1.0, .3
		)
		label.text = text
		if not SubtitleManager.skip_all_toggle:
			await tween_fade_in.finished
		timer.start(duration)
		if not SubtitleManager.skip_all_toggle:
			await timer.timeout
		
		tween_fade_out = create_tween()
		tween_fade_out.tween_property(
			self, 'modulate:a',
			0.0, .3
		)
		await tween_fade_out.finished
		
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
	if tween_fade_in and tween_fade_in.is_running():
		tween_fade_in.custom_step(1)
		
	if timer.time_left:
		timer.stop()
		timer.timeout.emit()
	
	if tween_fade_out and tween_fade_out.is_running():
		tween_fade_out.custom_step(1)

func toggle_mouse_input(toggle : bool) -> void:
	if toggle:
		mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

func skip_all() -> void:
	subtitle_queue.clear()
	handle_skip()
	playing = false
	toggle_mouse_input(false)
	
	
	
	
