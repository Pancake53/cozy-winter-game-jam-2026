extends Node


var subtitle : Subtitles:
	set(value):
		subtitle = value
		
		
var subtitle_playing : bool = false

func play_subtitle(text : String, duration : float = 5.0) -> void:
	await subtitle.play_subtitles(text, duration)
	
func toggle_skippable(toggle : bool) -> void:
	subtitle.skippable = toggle

func skip_to_next() -> void:
	subtitle.handle_skip()

func toggle_mouse_input(toggle : bool) -> void:
	subtitle.toggle_mouse_input(toggle)
