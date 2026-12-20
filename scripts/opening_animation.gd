extends Node2D
class_name OpeningAnimation

@onready var AP: AnimationPlayer = %AnimationPlayer
@onready var cinematic_camera: PhantomCamera2D = %Cinematic_camera
@export var introduction_dialogue: Array[String] = []
@onready var snowflake_holder: Node2D = %"Snowflake holder"

signal opening_animation_finished()
var animation_has_finished : bool = false

const INTRO = preload("uid://fa2dany6wyvm")

var idle : bool

func play_opening() -> void:
	CameraManager.to_camera(cinematic_camera)
	
	idle = true
	idle_animation()
	
	# dont play dialogue right away
	await get_tree().create_timer(2.0).timeout
	var i : int = 0
	for dialogue in introduction_dialogue:
		i += 0
		if i < 3:
			await SubtitleManager.play_subtitle(dialogue, 3.0)
		else:
			SubtitleManager.play_subtitle(dialogue, 3.0)
	idle = false
	snowflake_holder.global_position = Vector2.ZERO
	await camera_down()
	
func idle_animation() -> void:
	while idle:
		AP.play("snowflakes")
		await AP.animation_finished
		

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
	idle = false
	while AP.is_playing():
		AP.advance(AP.current_animation_length)


func _on_visibility_changed() -> void:
	print("opening animation visibility changed to: ", visible)
	
