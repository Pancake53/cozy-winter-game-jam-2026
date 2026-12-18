extends Node2D


enum STATE {MAIN_MENU, FIRST_DEN}

var current_state : STATE = STATE.MAIN_MENU

@onready var den_root: Node2D = %Den_Root
@onready var overview_camera: PhantomCamera2D = %overview_camera
@onready var cinematic_camera: PhantomCamera2D = %Cinematic_camera

@onready var main_menu: Node2D = %main_menu

var dens_dict : Dictionary = {}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#region Globals
	CameraManager.overview_camera = overview_camera
	
	#endregion
	
	main_menu.switch_to()
	for den in den_root.get_children():
		if den is Den:
			dens_dict[den.id] = den
		else:
			push_error('Tried adding: ', den, ' to den dict. Not of class Den')


func _on_main_menu_play_pressed() -> void:
	current_state = STATE.FIRST_DEN
	dens_dict[int(STATE.FIRST_DEN)].enter_level()
