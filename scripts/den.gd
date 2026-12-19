class_name Den extends Node2D
##
##Holds all the logic for the base class den (or level)
##
##Can be reused for different levels (inherit or export)
##

@export var id : int = -1
@export var decoration_items : Array[DecorationItem] # DecorationItem

@onready var camera: PhantomCamera2D = $PhantomCamera2D
@onready var canvas_layer: CanvasLayer = %CanvasLayer
@onready var ui: Control = %UI
@onready var bottom_container: CenterContainer = %Bottom

var coziness : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if id == -1:
		push_error('Set id for ', name)
		return	
	canvas_layer.visible = false
	ui.modulate.a = 0.0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('exit'):
		CameraManager.to_overview_camera()
		
#region Entering Level

## Pans camera to level, reveals the levels UI
func enter_level(character_items : Array[TextureRect] = []) -> void:
	# if we go about adding items to the character
	print("entering level");
	decoration_items.append_array(character_items)
	load_decorations(decoration_items)
	connect_signals(decoration_items)
	
	await CameraManager.to_camera(camera)
	canvas_layer.visible = true
	var tween = create_tween()
	ui.modulate.a = 0.0
	tween.tween_property(
		ui, 'modulate:a',
		1.0, 1.0
	).set_trans(Tween.TRANS_SINE)
	print("finished entering level level");


		
func load_decorations(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		bottom_container.add_item(decoration)
		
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
# 	canvas_layer.visible = true

func exit_level() -> void:
	
	var tween = create_tween()
	disconnect_signals(decoration_items)
	tween.tween_property(
		ui, 'modulate:a',
		0.0, 1.0
	).set_trans(Tween.TRANS_SINE)
	canvas_layer.visible = true

	CameraManager.to_overview_camera()


# From previous version before pull request #9.
# ## Pans camera to level, reveals the levels UI
# func enter_level(character_items : Array[TextureRect] = []) -> void:
# 	# if we go about adding items to the character
# 	decoration_items.append_array(character_items)
# 	load_decorations(decoration_items)
# 	connect_signals(decoration_items)
	
# 	await CameraManager.to_camera(camera)
# 	canvas_layer.visible = true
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
	pass


#region Signals

func disconnect_signals(decorations) -> void:
	for decoration in decorations:
		decoration.decoration_set.disconnect(_on_decoration_set)

func connect_signals(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		decoration.decoration_set.connect(_on_decoration_set)

func _on_decoration_set(decoration : DecorationItem) -> void:
	coziness += decoration.coziness
	decoration.reparent(bottom_container.get_parent())
	print(decoration.global_position - camera.global_position)
	
	if coziness >= 100:
		level_complete()

#endregion
