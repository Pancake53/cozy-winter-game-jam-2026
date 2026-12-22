extends Node

var current_camera : PhantomCamera2D
var overview_camera : PhantomCamera2D
var AP : AnimationPlayer

func to_camera(camera : PhantomCamera2D) -> void:
	if current_camera == camera:
		return
		
	if current_camera:
		current_camera.priority = 0
	
	if overview_camera.priority:
		overview_camera.priority = 0
		
	current_camera = camera
	current_camera.priority = 10
	await current_camera.tween_completed


func to_overview_camera() -> void:
	if current_camera == overview_camera:
		return
	if current_camera:
		current_camera.priority = 0
		
	current_camera = overview_camera
	current_camera.priority = 10
	
	await current_camera.tween_completed
	AP.play('overview_camera_movement')
	await AP.animation_finished
	
