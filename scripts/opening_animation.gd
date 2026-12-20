extends Node2D

@onready var AP: AnimationPlayer = %AnimationPlayer
@onready var cinematic_camera: PhantomCamera2D = %Cinematic_camera

signal opening_animation_finished()

func play_opening() -> void:
	CameraManager.to_camera(cinematic_camera)
	
	

func camera_down() -> void:
	AP.play("opening_animation")
	await AP.animation_finished
	opening_animation_finished.emit()
