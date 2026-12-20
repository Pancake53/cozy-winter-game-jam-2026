extends Node2D
class_name OpeningAnimation

@onready var AP: AnimationPlayer = %AnimationPlayer
@onready var cinematic_camera: PhantomCamera2D = %Cinematic_camera
@export var introduction_dialogue: Array[String] = []

signal opening_animation_finished()
var animation_has_finished : bool = false

func play_opening() -> void:
	CameraManager.to_camera(cinematic_camera)
	for dialogue in introduction_dialogue:
		SubtitleManager.play_subtitle(dialogue)
	await camera_down()
	
	

func camera_down() -> void:
	AP.play("opening_animation")
	await AP.animation_finished
	animation_has_finished = true
	print("finished opening animation")
	opening_animation_finished.emit()
	visible = false
	for child in get_children():
		visible = false



func skip_animation() -> void:
	AP.advance(AP.current_animation_length)


func _on_visibility_changed() -> void:
	print("opening animation visibility changed to: ", visible)
	
