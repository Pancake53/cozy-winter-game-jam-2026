extends Node2D

signal play_pressed()
@onready var camera: PhantomCamera2D = %camera
@onready var ui: Control = %UI


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ui.modulate.a = 0.0
	ui.size = get_viewport_rect().size
	ui.position = Vector2.ZERO

func switch_to() -> void:
	var tween = create_tween()
	
	CameraManager.to_camera(camera)
	
	#await get_tree().create_timer(0.5).timeout
	
	tween.tween_property(
		ui, 'modulate:a',
		1.0, 3.0
	).set_trans(Tween.TRANS_SINE)
	
	

func _on_play_pressed() -> void:
	var tween = create_tween()
	
	tween.tween_property(
		ui, 'modulate:a',
		0, 1.0
	).set_trans(Tween.TRANS_SINE)
	
	
	play_pressed.emit()
