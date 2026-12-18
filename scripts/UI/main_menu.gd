extends Control

signal play_pressed()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.



func _on_play_pressed() -> void:
	var tween = create_tween()
	
	tween.tween_property(
		self, 'modulate:a',
		0, 1.0
	).set_trans(Tween.TRANS_SINE)
	
	
	play_pressed.emit()
