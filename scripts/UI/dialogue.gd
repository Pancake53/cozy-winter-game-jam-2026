class_name Dialogue extends Control

@onready var label: RichTextLabel = %RichTextLabel
@onready var timer: Timer = %Timer

var playing : bool = false
var skippable : bool = true
var mouse
var subtitle_queue : Array[Dictionary] = []
@onready var ornament : TextureRect = $"../Ornament"
var tween_fade_in : Tween
var tween_fade_out : Tween

signal on_subtitle_finished(text)

func _ready() -> void:
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL # -> focused so it gets space input at all times
	

func play_subtitles(text: String, duration : float = 5.0) -> void:
	subtitle_queue.append({
		'text' : text,
		'duration' : duration,
	})
	
	if not playing:
		play_queue()
		toggle_mouse_input(true)
	
	while true:
		
		var finished_subtitle : String = await on_subtitle_finished
		if finished_subtitle == text:
			break

func play_queue() -> void:
	DialogueManager.toggle_skippable(true)
	DialogueManager.toggle_mouse_input(true)
	playing = true
	toggle_mouse_input(!skippable)
	
	while not subtitle_queue.is_empty():
		var dict : Dictionary = subtitle_queue.pop_front()
		var text : String = dict['text']
		var duration : float = dict['duration']
		
		var fade_duration : float = 0.3
		tween_fade_in = create_tween()
		tween_fade_in.tween_property(
			self, 'modulate:a',
			1.0, fade_duration
		)
		label.text = text.replace("[ornament]", "")
		
		if text.rfind("[ornament]") != -1:
			ornament.visible = true
			tween_fade_in.parallel().tween_property(ornament, "modulate:a", 1.0, fade_duration)
			
		await tween_fade_in.finished
		
			
		timer.start(duration)
		await timer.timeout
		
		tween_fade_out = create_tween()
		tween_fade_out.tween_property(
			self, 'modulate:a',
			0.0, fade_duration
		)
		
		if text.rfind("[ornament]") != -1:
			tween_fade_out.parallel().tween_property(ornament, "modulate:a", 0.0, fade_duration)
			tween_fade_out.tween_callback(func(): ornament.visible = false)
		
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
		
		#print_debug('Subtitles handling input: SPACE')
		handle_skip()
		accept_event()

	if event.is_action_pressed('mouse_left'):
		
		#print_debug('Subtitles handling input: MOUSE LEFT')
		handle_skip()
		accept_event()


func handle_skip() -> void:
	if timer.time_left:
		timer.stop()
		timer.timeout.emit()
	elif tween_fade_in and tween_fade_in.is_running():
		tween_fade_in.custom_step(1)
	elif tween_fade_out and tween_fade_out.is_running():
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
	
