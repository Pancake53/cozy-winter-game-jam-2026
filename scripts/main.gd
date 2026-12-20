extends Node2D


enum STATE {MAIN_MENU, FIRST_DEN, SECOND_DEN, THIRD_DEN, FOURTH_DEN}

var current_state : STATE = STATE.MAIN_MENU

@onready var den_root: Node2D = %Den_Root
@onready var overview_camera: PhantomCamera2D = %overview_camera


@onready var main_menu: Control = %main_menu
@onready var subtitles_ui: Subtitles = %subtitles


@onready var opening_animation: Node2D = %"Opening Animation"

var dens_dict : Dictionary = {}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#region Globals
	CameraManager.overview_camera = overview_camera
	SubtitleManager.subtitle = subtitles_ui
	#endregion
	
	#main_menu.switch_to()
	
	play_intro()

func play_intro() -> void:
	await opening_animation.play_opening()
	for den in den_root.get_children():
		if den is Den:
			dens_dict[den.id] = den
			den.on_level_complete.connect(_on_level_complete)
			
		else:
			push_error('Tried adding: ', den, ' to den dict. Not of class Den')
			
	current_state = STATE.FIRST_DEN
	dens_dict[int(STATE.FIRST_DEN)].enter_level()

func _on_main_menu_play_pressed() -> void:
	play_intro()

#region Signals

## moves to overview and after that to the next level
func _on_level_complete(id : int) -> void:
	current_state = id + 1 as STATE
	await CameraManager.to_overview_camera()
	dens_dict[int(current_state)].enter_level()

#endregion
