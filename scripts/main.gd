extends Node2D


enum STATE {MAIN_MENU, FIRST_DEN, SECOND_DEN, THIRD_DEN, FOURTH_DEN, FIFTH_DEN, COMPLETE}

var current_state : STATE = STATE.MAIN_MENU

@onready var den_root: Node2D = %Den_Root
@onready var overview_camera: PhantomCamera2D = %overview_camera
@onready var ap: AnimationPlayer = %AP


@onready var main_menu: Control = %main_menu
@onready var subtitles_ui: Subtitles = %subtitles

const INTRO = preload("uid://fa2dany6wyvm")
const MAINTHEME = preload("uid://dwmp1ytrh1oyr")
const OUTRO = preload("uid://fbh52x7ig2td")



@onready var opening_animation: OpeningAnimation = %"Opening Animation"

@onready var music_player: AudioStreamPlayer = %MusicPlayer
@onready var sfx_player: AudioStreamPlayer = %SoundPlayer


@onready var _4_cushions: Sprite2D = %"4Cushions"
@onready var _6_tree_lights: Sprite2D = %"6TreeLights"
@onready var _7_food: Sprite2D = %"7Food"
@onready var _9_lights: Sprite2D = %"9Lights"
@onready var _10_foreground_lights: Sprite2D = %"10ForegroundLights"
@onready var _11_animals: Sprite2D = %"11Animals"
@onready var outro: Node2D = $Outro

@onready var ornaments : Array[Ornament] = [
	%OrnamentMice,
	%OrnamentHedgehog,
	%OrnamentBeaver,
	%OrnamentFox,
	%Star
]
var dens_dict : Dictionary[int, Den] = {}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#region Globals
	CameraManager.overview_camera = overview_camera
	CameraManager.AP = ap
	
	SubtitleManager.subtitle = subtitles_ui
	
	AudioManager.music_player = music_player
	AudioManager.sfx_player = sfx_player
	#endregion
	
	main_menu.switch_to()
	AudioManager.play_music(INTRO, 8.5)

	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true
	#play_intro()

func play_intro() -> void:
	SubtitleManager.toggle_mouse_input(true)
	
	await opening_animation.play_opening()
	
	start_game()

func start_game() -> void:
	

	for den in den_root.get_children():
		if den is Den:
			dens_dict[den.id] = den
			den.on_level_complete.connect(_on_level_complete)
			
	den_root.visible = true
	current_state = STATE.FIRST_DEN
	if int(STATE.FIRST_DEN) in dens_dict.keys():
		var first_den : Den = dens_dict[int(STATE.FIRST_DEN)]
		first_den.unlocked = true
		first_den.enter_level()
	
	AudioManager.play_music(MAINTHEME)
	

func _on_main_menu_play_pressed() -> void:
	play_intro()

#region Signals

## moves to overview and after that to the next level
func _on_level_complete(id : int) -> void:
	current_state = id + 1 as STATE
	
	handle_state_change()
	

#endregion

func _input(event: InputEvent) -> void:
	var opening_playing = opening_animation.animation_has_started and not opening_animation.animation_has_finished
	if opening_playing and event.is_action_pressed("start_game_shortcut"):
		await skip_intro()
		DialogueManager.skip_all()
		SubtitleManager.skip_all()
		await get_tree().create_timer(0.5).timeout
		DialogueManager.stop_skipping()
		SubtitleManager.stop_skipping()
		
	if opening_playing and event.is_action_pressed("skip_sequence"):
		skip_intro()
	
		
	if event.is_action_pressed("outro_shortcut"):
		play_outro()
	if event.is_action_pressed("skip_level"):
		_on_level_complete(current_state as int)
	if event.is_action_pressed("mouse_left"):
		AudioManager.play_sfx(AudioManager.SFX.CLICK, .1)

func skip_intro():
	print_debug("starting game directly")
	DialogueManager.skip_all()
	SubtitleManager.skip_all()
	#await get_tree().create_timer(1.0).timeout
	opening_animation.skip_animation()
	#await get_tree().create_timer(1.5).timeout
	#DialogueManager.skip_all()
	#SubtitleManager.skip_all()
	opening_animation.skip_animation()
	await opening_animation.opening_animation_finished
	DialogueManager.stop_skipping()
	SubtitleManager.stop_skipping()
		

func get_current_ornament():
	return ornaments[int(current_state)-1].texture
	
func play_outro() -> void:
	AudioManager.play_music(OUTRO)
	
	outro.play_outro()

	opening_animation.idle_animation()

func handle_state_change() -> void:
	ornaments[int(current_state)-2].visible = true
	match current_state:
		STATE.SECOND_DEN:
			_4_cushions.visible = true
			_6_tree_lights.visible = true
			await CameraManager.to_overview_camera()
			dens_dict[int(current_state)].unlocked = true
			dens_dict[int(current_state)].enter_level()
		STATE.THIRD_DEN:
			_7_food.visible = true
			await CameraManager.to_overview_camera()
			dens_dict[int(current_state)].unlocked = true
			dens_dict[int(current_state)].enter_level()

		STATE.FOURTH_DEN:
			_9_lights.visible = true
			await CameraManager.to_overview_camera()
			dens_dict[int(current_state)].unlocked = true
			dens_dict[int(current_state)].enter_level()
		STATE.FIFTH_DEN:
			_10_foreground_lights.visible = true
			await CameraManager.to_overview_camera()
			dens_dict[int(current_state)].unlocked = true
			dens_dict[int(current_state)].enter_level()
		STATE.COMPLETE:
			_11_animals.visible = true
			play_outro()
