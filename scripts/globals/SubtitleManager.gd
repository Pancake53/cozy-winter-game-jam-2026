extends Node


var subtitle : Subtitles:
	set(value):
		subtitle = value
		
var skip_all_toggle : bool = false

var subtitle_playing : bool = false

func play_subtitle(text : String, duration : float = 5.0,await_finish : bool = false) -> void:
	if skip_all_toggle:
		return
	await subtitle.play_subtitles(text, duration, await_finish)
	
func toggle_skippable(toggle : bool) -> void:
	subtitle.skippable = toggle

func skip_to_next() -> void:
	subtitle.handle_skip()

func toggle_mouse_input(toggle : bool) -> void:
	subtitle.toggle_mouse_input(toggle)

func skip_all() -> void:
	subtitle.skip_all()
	skip_all_toggle = true

func stop_skipping() -> void:
	skip_all_toggle = false
