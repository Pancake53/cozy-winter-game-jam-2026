extends Node

var dialogue : Dialogue:
	set(value):
		dialogue = value
		
var skip_all_toggle : bool = false
		
var subtitle_playing : bool = false

func play_subtitle(text : String, duration : float = 5.0) -> void:
	if dialogue:
		if skip_all_toggle:
			return
		
		await dialogue.play_subtitles(text, duration)
	
func toggle_skippable(toggle : bool) -> void:
	if dialogue:
		
		dialogue.skippable = toggle

func skip_to_next() -> void:
	if dialogue:
		
		dialogue.handle_skip()

func toggle_mouse_input(toggle : bool) -> void:
	if dialogue:
		
		dialogue.toggle_mouse_input(toggle)

func skip_all() -> void:
	if dialogue:
		
		dialogue.skip_all()
	skip_all_toggle = true

func stop_skipping() -> void:
	skip_all_toggle = false
