extends Node2D

@onready var AP: AnimationPlayer = %AnimationPlayer
@onready var outro_cam: PhantomCamera2D = %outro_cam


func play_outro() -> void:
	await CameraManager.to_camera(outro_cam)
	AP.play('outro')
