extends Node2D

@onready var AP: AnimationPlayer = %AnimationPlayer
@onready var outro_cam: PhantomCamera2D = %outro_cam

@export var subtitles_array : Array[String] 
@onready var label: Label = %Label

signal outro_has_finished

func _ready() -> void:
	label.visible = false
	label.modulate.a = 0.0

func play_outro() -> void:
	for subtitle in subtitles_array:
		SubtitleManager.play_subtitle(subtitle, 5.0)
	await CameraManager.to_camera(outro_cam)
	AP.play('outro')
	
	await AP.animation_finished
	label.visible = true
	
	var tween = create_tween()
	
	tween.tween_property(
		label, 'modulate:a',
		1.0, 2.0
	)
