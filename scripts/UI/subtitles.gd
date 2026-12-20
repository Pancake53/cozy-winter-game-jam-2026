class_name Subtitles extends Control

@onready var label: Label = %Label

var playing : bool = false
var subtitle_queue : Array[Dictionary] = []

func play_subtitles(text: String, duration : float = 3.0) -> void:
	subtitle_queue.append({
		'text' : text,
		'duration' : duration
	})
	
	if not playing:
		play_queue()
		
	

func play_queue() -> void:
	playing = true
	
	while not subtitle_queue.is_empty():
		var dict : Dictionary = subtitle_queue.pop_front()
		var text : String = dict['text']
		var duration : float = dict['duration']
		
		var tween = create_tween()
		tween.tween_property(
			self, 'modulate:a',
			1.0, .3
		)
		label.text = text

		await get_tree().create_timer(duration).timeout
		
		
		tween.tween_property(
			self, 'modulate:a',
			0.0, .3
		)
		
		await tween.finished
		
	playing = false
