extends Control

signal play_pressed()
@onready var ui: Control = %UI

@export var play_button : Button
@export var play_hover_animation_duration : float = 0.5
@export var play_hover_initial_opacity : float = 0.8
@export var play_hover_final_scale : Vector2 = Vector2(1.2,1.2)
var play_tween : Tween = null



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#ui.modulate.a = 0.0
	ui.size = get_viewport_rect().size
	ui.position = Vector2.ZERO
	play_button.modulate.a = play_hover_initial_opacity

func switch_to() -> void:
	ui.modulate.a = 1.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	#var tween = create_tween()
	
	
	#await get_tree().create_timer(0.5).timeout
	

func _on_play_pressed() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween = create_tween()
	
	tween.tween_property(
		ui, 'modulate:a',
		0, 1.0
	).set_trans(Tween.TRANS_SINE)
	
	focus_mode = Control.FOCUS_NONE
	process_mode = Node.PROCESS_MODE_DISABLED
	visible = false
	play_pressed.emit()
	queue_free()




func _on_play_mouse_entered() -> void:
	print_debug("play mouse entered")
	if play_tween != null:
		play_tween.stop()
	play_tween = get_tree().create_tween()
	play_tween.tween_property(play_button, "modulate:a", 1.0, play_hover_animation_duration)
	play_tween.parallel()
	play_tween.tween_property(play_button.get_node("TextureRect"), "offset_transform_scale", play_hover_final_scale, play_hover_animation_duration)


func _on_play_mouse_exited() -> void:
	if play_tween != null:
		play_tween.stop()
	play_tween = get_tree().create_tween()
	play_tween.tween_property(play_button, "modulate:a", play_hover_initial_opacity, play_hover_animation_duration)
	play_tween.parallel()
	play_tween.tween_property(play_button.get_node("TextureRect"), "offset_transform_scale", Vector2.ONE, play_hover_animation_duration)
