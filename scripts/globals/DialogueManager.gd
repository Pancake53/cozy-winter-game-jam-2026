extends Node

var dialogue : Dialogue:
	set(value):
		dialogue = value
		
var subtitle_playing : bool = false

func play_subtitle(text : String, duration : float = 5.0) -> void:
	await dialogue.play_subtitles(text, duration)
	
func toggle_skippable(toggle : bool) -> void:
	dialogue.skippable = toggle

func skip_to_next() -> void:
	dialogue.handle_skip()

func toggle_mouse_input(toggle : bool) -> void:
	dialogue.toggle_mouse_input(toggle)
