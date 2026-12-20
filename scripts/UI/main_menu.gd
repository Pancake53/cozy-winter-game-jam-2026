extends Control

signal play_pressed()
@onready var ui: Control = %UI


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ui.modulate.a = 0.0
	ui.size = get_viewport_rect().size
	ui.position = Vector2.ZERO

func switch_to() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	var tween = create_tween()
	
	
	#await get_tree().create_timer(0.5).timeout
	
	tween.tween_property(
		ui, 'modulate:a',
		1.0, .5
	).set_trans(Tween.TRANS_SINE)
	
	

func _on_play_pressed() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween = create_tween()
	
	tween.tween_property(
		ui, 'modulate:a',
		0, 1.0
	).set_trans(Tween.TRANS_SINE)
	
	focus_mode = Control.FOCUS_NONE
	play_pressed.emit()
