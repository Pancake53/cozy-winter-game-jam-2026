class_name Den extends Node2D
##
##Holds all the logic for the base class den (or level)
##
##Can be reused for different levels (inherit or export)
##
@export var id : int = -1
@export var unlocked : bool = false
@export var in_level : bool = false
@export var preceding_path_shadow : Node2D
@onready var den_shadow : Node2D = %DenShadow

@onready var progress_container: PanelContainer = %"Progress Container"
@onready var camera: PhantomCamera2D = $PhantomCamera2D
@onready var ui: Control = %UI
@onready var drop_off_area_root: Node2D = %drop_off_area_root
@onready var item_containers : Dictionary[DecorationItem.Category, ItemContainer] = {
	DecorationItem.Category.LIGHTING: $UI/item_container_lighting,
	DecorationItem.Category.WEARABLES: $UI/item_container_wearables,
	DecorationItem.Category.FURNITURE: $UI/item_container_furniture,
	DecorationItem.Category.WALL_HANGABLES: $UI/item_container_hangable,
	DecorationItem.Category.BEDDING: $UI/item_container_bedding
}

@export var inventory_position_marker : Marker2D
@export var coziness_values : Dictionary[DecorationItem.Category, CozinessForCategory]
@export var default_coziness : int = 10
var tutorial_text : Array[String] = [
	"Here is how you can help them settle in and decorate their temporary home for the coldest months",
	"Based on the spot you click on, you will be able to select a vast array of items specific to that area and try them on for good measure.",
	"Drag them to the spot (or another spot of the same type) to place it",
	"They will show a preference for certain items to be by their side as they drift into dreamland.",
	"If any item combination of your choosing contains them, you will make them very happy!",
	"Decorate to your heart’s content while keeping an eye on the comfort bar",
	"Help them keep warm by giving them something nice to wear.",
	"Once it reaches a certain threshold, they’ll be ready to peacefully get to sleep!",
	"Feel free to experiment with everything that’s available to you.",
]
var areas : Array[DecorationDropOffArea]

@onready var animal : Animal = $Animal2
var coziness_dict : Dictionary[DecorationItem.Category, Array] = {}


var coziness : int = 0

# VFX
@onready var vfx_root: Node2D = %VFX_root
@onready var default_vfx: GPUParticles2D = %default_vfx
@onready var like_vfx: GPUParticles2D = %like_vfx

enum effect {confused, normal, like}
@export var effect_colours : Dictionary[effect, Color] = {
	effect.confused : Color(0.067, 0.078, 0.082),
	effect.normal : Color(0.646, 0.608, 0.529, 1.0),
	effect.like : Color(0.671, 0.431, 0.0, 1.0),
}
var def_vfx_material : ParticleProcessMaterial
#


@onready var restart_important_dialogue: TextureButton = %restart_important_dialogue
var playing_dialogue : bool = false



signal on_level_complete(id: int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if id == -1:
		push_error('Set id for ', name)
		return	
	
	for item_container : ItemContainer in item_containers.values():
		item_container.visible = false
		item_container.process_mode = Node.PROCESS_MODE_DISABLED
	
	
	ui.modulate.a = 0.0
	
	areas.assign(drop_off_area_root.get_children().filter(func(a): return a is DecorationDropOffArea))
	
	if id == 1:
		for area in areas:
			print_debug('Area ID: ', area.area_id, ', Area Name: ', area.name)
	#
	for category_id in item_containers.keys():
		var item_container = item_containers[category_id]
		#if !item_container.decorations_loaded.is_connected(_on_decorations_loaded):
		#	item_container.decorations_loaded.connect(_on_decorations_loaded)
		item_container.category_id = category_id
		item_container.inventory_position_marker = inventory_position_marker
	
	restart_important_dialogue.pressed.connect(_on_restart_important_dialogue_pressed)
	

func _input(event: InputEvent) -> void:
	if not in_level:
		return
	# also half broken and uneeded
	#if event.is_action_pressed('exit'):
	#	in_level = false
	#	CameraManager.to_overview_camera()
		

#region Entering Level

## Pans camera to level, reveals the levels UI
func enter_level(_character_items : Array[DecorationItem] = []) -> void:
	
	if in_level or not unlocked:
		return
	if den_shadow.visible:
		var shadow_tween = get_tree().create_tween()
		var shadow_disperse_duration = 0.5
		shadow_tween.tween_property(den_shadow, "modulate:a", 0.0, shadow_disperse_duration)
		if preceding_path_shadow != null:
			shadow_tween.parallel().tween_property(preceding_path_shadow, "modulate:a", 0.0, shadow_disperse_duration)
		shadow_tween.chain().tween_callback(func(): den_shadow.visible = false)
	in_level = true
	# if we go about adding items to the character
	print_debug("entering level");
	connect_item_containers()
	connect_area_signals()
	
	await CameraManager.to_camera(camera)
	
	
	var tween = create_tween()
	ui.modulate.a = 0.0
	tween.tween_property(
		ui, 'modulate:a',
		1.0, 1.0
	).set_trans(Tween.TRANS_SINE)
	print_debug("finished entering level level");
	await animal.react(Animal.Reaction.INTRODUCTION)
	print_debug('animal reaction finished')
	if id == 1:
		for dialogue in tutorial_text:
			await SubtitleManager.play_subtitle(dialogue)
		
		
	print_debug('tutorial text finished')
	
	restart_important_dialogue.fade_in()

func connect_item_containers() -> void:
	for item_container in item_containers.values():
		item_container.inventory_position_marker = inventory_position_marker
		if item_container.category_id >= 0:
			var category_coziness : CozinessForCategory = coziness_values.get(item_container.category_id)
			if category_coziness and category_coziness.coziness_values:
				item_container.coziness_values = category_coziness.coziness_values
			
			if item_container.default_coziness <= 0:
				if category_coziness and category_coziness.default_coziness > 0:
					item_container.default_coziness = category_coziness.default_coziness
				elif default_coziness:
					item_container.default_coziness = default_coziness
	for area in areas:
		if area.category_id >= 0:
			area.item_container = item_containers[area.category_id]
			
			
			#if area.category_id not in coziness_dict.keys():
			#	coziness_dict[area.category_id] = 0
			#else:
			#	push_error('There is two drop off areas with same id in level, ', name)
			#	return
		else:
			push_error('Invalid id in ', area.name)
			return
		
func connect_area_signals() -> void:
	var i : int = 0
	for area in areas:
		
		area.area_id = i
		area.area_selected.connect(on_area_selected)
		area.update_coziness.connect(on_update_coziness)
		
		i += 1

func disconnect_area_signals() -> void:
	for area in areas:
		area.area_selected.disconnect(on_area_selected)
		area.update_coziness.disconnect(on_update_coziness)
#endregion

#region Exit Level

func exit_level() -> void:
	in_level = false
	var tween = create_tween()
	disconnect_area_signals()
	tween.tween_property(
		ui, 'modulate:a',
		0.0, 1.0
	).set_trans(Tween.TRANS_SINE)
	
	await CameraManager.to_overview_camera()
		
#endregion

func level_complete() -> void:
	for area in areas:
		area.unselect()
	
	# Hide slowly bar
	var tween := create_tween()
	tween.tween_property(
		progress_container, 'modulate:a',
		0.0, 15.0
	).set_ease(Tween.EASE_IN)
	
	AudioManager.play_sfx(AudioManager.SFX.SNOWCLICK, 0.15)
	restart_important_dialogue.fade_out()	
	await animal.react(Animal.Reaction.OUTRO)
	on_level_complete.emit(id)


#region Signals

func on_area_selected(selected_area : DecorationDropOffArea) -> void:

	#print_debug("area selected: ", area.name)
	for area in areas:
		print_debug('Area ID: ', area.area_id, ', Area Name: ', area.name)
		if area == selected_area:
			continue
		await area.unselect()
		
	selected_area.select()

func on_update_coziness(area_coziness : int, pos_for_vfx : Vector2, total_item_size : Vector2) -> void:
	print_debug("updating coziness")
	vfx_on_set(area_coziness, pos_for_vfx, total_item_size)
	var sum : int = 0
	for area : DecorationDropOffArea in areas:
		sum += area.area_coziness
	coziness = sum
	progress_container.update_progress(maxi(0, mini(coziness, 100)))
	if area_coziness == 60:
		AudioManager.play_sfx(AudioManager.SFX.SNOWCLICK, 0.1)
		animal.react(Animal.Reaction.POSITIVE)
	elif area_coziness == -60:
		animal.react(Animal.Reaction.NEGATIVE)
	if coziness >= 100:
		level_complete()


func _on_restart_important_dialogue_pressed() -> void:
	if playing_dialogue:
		return
		
	playing_dialogue = true
	restart_important_dialogue.disabled = true
	restart_important_dialogue.update_modulate_based_on_state()
	
	await animal.react(Animal.Reaction.HINTS)
	
	playing_dialogue = false
	restart_important_dialogue.disabled = false
	restart_important_dialogue.update_modulate_based_on_state()
	

#endregion


func _on_den_selecting_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if in_level:
		return
	# half broken and uneeded
	#if event is InputEvent:
	#	if event.is_action_pressed("mouse_left"):
	#		enter_level()

#func _on_decorations_loaded(category: DecorationItem.Category, decorations: Array[DecorationItem]):
#	for area in areas:
#		if area.category_id == category:
#			area.connect_decoration_signals(decorations)


#region vfx

func vfx_on_set(area_coziness : int, pos_for_vfx : Vector2, total_item_size) -> void:
	
	# Pos is center of the item, scale is determined by items textures total size = size * scale 
	# The vfx scale is calculated total size / number
	
	var vfx_scale : Vector2 = total_item_size / 75.0
	vfx_scale = vfx_scale.clamp(
		Vector2(1.0, 1.0),
		Vector2(2.5, 2.5),
	)
	
	vfx_root.global_position = pos_for_vfx
	vfx_root.scale = vfx_scale
	print_debug('VFX scale: ', vfx_scale)
	
	if area_coziness < 0:
		default_vfx.modulate = effect_colours[effect.confused]
		default_vfx.process_material.set('direction', Vector3(0.0, 1.0, 0.0)) # Down
		default_vfx.process_material.set('spread', 90.0) # Down 180 degrees
		
		
		
	elif area_coziness > 20:
		default_vfx.modulate = effect_colours[effect.like]
		default_vfx.process_material.set('direction', Vector3(0.0, -1.0, 0.0)) # Up
		default_vfx.process_material.set('spread', 90.0) # Up 180 degrees
		
		like_vfx.restart()
		
	else:
		default_vfx.modulate = effect_colours[effect.normal]
		default_vfx.process_material.set('direction', Vector3(0.0, -1.0, 0.0)) # Up
		default_vfx.process_material.set('spread', 130.0) # Up 260 degrees
		
		
		
	default_vfx.restart()


#endregion
