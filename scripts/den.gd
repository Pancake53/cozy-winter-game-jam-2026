class_name Den extends Node2D
##
##Holds all the logic for the base class den (or level)
##
##Can be reused for different levels (inherit or export)
##
@export var id : int = -1


@onready var progress_container: PanelContainer = %"Progress Container"
@onready var camera: PhantomCamera2D = $PhantomCamera2D
@onready var ui: Control = %UI
@onready var drop_off_area_root: Node2D = %drop_off_area_root
var areas : Array[Node]
var animal : DecorationDropOffArea
var coziness_dict : Dictionary = {}

var coziness : int = 0

signal on_level_complete()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if id == -1:
		push_error('Set id for ', name)
		return	
	
	ui.modulate.a = 0.0
	
	areas = drop_off_area_root.get_children()
	
	

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('exit'):
		CameraManager.to_overview_camera()
		

#region Entering Level

## Pans camera to level, reveals the levels UI
func enter_level(_character_items : Array[DecorationItem] = []) -> void:
	# if we go about adding items to the character
	print("entering level");
	create_coziness_dict()
	connect_area_signals()
	
	await CameraManager.to_camera(camera)
	
	var tween = create_tween()
	ui.modulate.a = 0.0
	tween.tween_property(
		ui, 'modulate:a',
		1.0, 1.0
	).set_trans(Tween.TRANS_SINE)
	print("finished entering level level");

func create_coziness_dict() -> void:
	for area in areas:
		if area.category_id > 0: 
			if area.category_id not in coziness_dict.keys():
				coziness_dict[area.category_id] = 0
			else:
				push_error('There is two drop off areas with same id in level, ', name)
				return
		else:
			push_error('Invalid id in ', area.name)
			return
		
func connect_area_signals() -> void:
	for area in areas:
		area.area_selected.connect(on_area_selected)
		area.update_coziness.connect(on_update_coziness)

func disconnect_area_signals() -> void:
	for area in areas:
		area.area_selected.disconnect(on_area_selected)
		area.update_coziness.disconnect(on_update_coziness)
#endregion

#region Exit Level
## Hides level UI, 
# func exit_level() -> void:
	
# 	var tween = create_tween()
# 	disconnect_signals(decoration_items)
# 	tween.tween_property(
# 		ui, 'modulate:a',
# 		0.0, 1.0
# 	).set_trans(Tween.TRANS_SINE)
# 	

func exit_level() -> void:
	
	var tween = create_tween()
	disconnect_area_signals()
	tween.tween_property(
		ui, 'modulate:a',
		0.0, 1.0
	).set_trans(Tween.TRANS_SINE)

	await CameraManager.to_overview_camera()
	


# From previous version before pull request #9.
# ## Pans camera to level, reveals the levels UI
# func enter_level(character_items : Array[TextureRect] = []) -> void:
# 	# if we go about adding items to the character
# 	decoration_items.append_array(character_items)
# 	load_decorations(decoration_items)
# 	connect_signals(decoration_items)
	
# 	await CameraManager.to_camera(camera)
# 	
# 	var tween = create_tween()
# 	ui.modulate.a = 0.0
# 	tween.tween_property(
# 		ui, 'modulate:a',
# 		1.0, 1.0
# 	).set_trans(Tween.TRANS_SINE)
		
#endregion

# From previous version before pull request #9.
# #region Exit Level
# ## Hides level UI, 




# #endregion

func level_complete() -> void:
	on_level_complete.emit()


#region Signals

func on_area_selected(area_id : int) -> void:
	for area in drop_off_area_root.get_children():
		if area.category_id != area_id:
			area.unselect()

func on_update_coziness(area_id: int, area_coziness : int) -> void:
	coziness_dict[area_id] = area_coziness
	var sum : int = 0
	for value in coziness_dict.values():
		sum += value
	coziness = sum
	progress_container.update_progress(mini(coziness, 100))
	if coziness >= 100:
		level_complete()


	
	

#endregion
