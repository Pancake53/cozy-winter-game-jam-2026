class_name Den extends Node2D
##
##Holds all the logic for the base class den (or level)
##
##Can be reused for different levels (inherit or export)
##

@export var id : int = -1
@onready var camera: PhantomCamera2D = %PhantomCamera2D
@onready var level_ui: CanvasLayer = %Level_UI


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	level_ui.visible = false


func enter_level() -> void:
	await CameraManager.to_camera(camera)
	level_ui.visible = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('exit'):
		CameraManager.to_overview_camera()
