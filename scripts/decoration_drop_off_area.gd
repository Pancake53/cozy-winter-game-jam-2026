class_name DecorationDropOffArea
extends Area2D


@export var category_id : DecorationItem.Category 
@export var area_id : int = 0
@export var items_data : Array[DecorationItemData]


@export var marker : Marker2D
@export var markers : Dictionary[DecorationItem.Subcategory, Marker2D] = {}
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@export var item_container: ItemContainer 
@onready var glow_sprite: Sprite2D = $Sprite2D

@onready var default_vfx: GPUParticles2D = %normal
@onready var like_vfx: GPUParticles2D = %perfect

enum effect {confused, normal, like}

@export var effect_colours : Dictionary[effect, Color]

var selected : bool = false
var occupied : bool = false
var area_coziness : int = 0
var placed_decoration_item : DecorationItem
var styleboxes : Dictionary[DecorationItem.Category, StyleBox] = {
	
}
var process_material : ParticleProcessMaterial

signal area_selected(area)
signal update_coziness(area_coziness)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	match category_id:
		DecorationItem.Category.WEARABLES:
			z_index += 10
		DecorationItem.Category.BEDDING:
			z_index += 5
	if category_id == null:
		push_error('Not set category for: ', name)
		return
		
	if !marker:
		push_error('Not set export marker for: ', name)
		return
	
	if items_data.size() == 0:
		push_warning('No items data in drop off area')
	
	if not markers.has(DecorationItem.Subcategory.NONE):
		markers[DecorationItem.Subcategory.NONE] = marker
		
	var full_opacity := glow_sprite.self_modulate.a
	var tween = get_tree().create_tween().set_loops()
	var flashing_duration := 5.0
	tween.tween_property(glow_sprite, "self_modulate:a", 0.0, flashing_duration/2)
	tween.tween_property(glow_sprite, "self_modulate:a", full_opacity, flashing_duration/2)
	process_material = default_vfx.process_material
# Removing Keeps in memory but stops bad touchy touchy (i think)
#region Show Hide Load
		
func show_ui(_inventory : Array[DecorationItem] = []) -> void:
	item_container.process_mode = Node.PROCESS_MODE_PAUSABLE
	item_container.show_ui()
	
func hide_ui() -> void:
	await item_container.hide_ui()
	item_container.process_mode = Node.PROCESS_MODE_DISABLED
	
	
# Container handels _decorations set signal from decoration_item 
#    -> calls area's handle_decoration_set

#func disconnect_decoration_signals(decorations : Array[DecorationItem]) -> void:
#	for decoration in decorations:
#		decoration.decoration_set.disconnect(_on_decoration_set)
#
#func connect_decoration_signals(decorations : Array[DecorationItem]) -> void:
#	for decoration in decorations:
#		decoration.decoration_set.connect(_on_decoration_set)

#endregion


#region Input

## Am i rardet for using this who knows -> it seems to work tho
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is not InputEventMouse:
		return
	if event is InputEventMouseMotion:
		if item_container and !selected:
			hover_animation()
	if event.is_action_pressed("mouse_left"):
		get_viewport().set_input_as_handled()
		handle_selection()

func handle_selection() -> void:
	#print_debug('--- ---- --- ---- --- --- ---')
	#print_debug('Handling Selection in ', name, ', previous selected: ', selected)
	if !selected:
		area_selected.emit(self)
	else:
		unselect()
		
# Called from den class
func select() -> void:
	if !selected:
		#print_debug('Selected: ', name, ' Area')
		
		selected = true
		show_ui()
		#print_debug('Selected: ', name, ' Area, State Of Selected: ', selected)
		
func unselect() -> void:
	#print_debug('unselect triggered in area: ', name, ' selection state : ', selected)
	if selected:
		#print_debug(item_container.name, ' hiding, according to Area')
		await hide_ui()
		selected = false
		#print_debug(item_container.name, ' is hidden now, according to Area')
	
#endregion

#region Animation

func hover_animation() -> void:
	pass

func select_animation() -> void:
	pass

#endregion

func _debug() -> void:
	print_debug('Area Position: ', position)
	print_debug('Hitbox Position: ', collision_shape.position)

func handle_decoration_set(decoration : DecorationItem) -> void:
	print_debug("decoration set: ", decoration.name, " for area: ", name)

	area_coziness = decoration.coziness
	
	if occupied:
		item_container.add_item(placed_decoration_item)
		placed_decoration_item.restore_inventory_state()
		#placed_decoration_item.handle_return()
	update_coziness.emit(area_coziness)
	placed_decoration_item = decoration
	occupied = true
	#print_debug(decoration.global_position - camera.global_position)
	
	vfx_on_set()
	sfx_on_set()

func get_marker(decoration_data : DecorationItemData):
	return markers.get(decoration_data.subcategory_id, marker)
		
func vfx_on_set() -> void:
	
	
	
	if area_coziness < 0:
		default_vfx.modulate = effect_colours[effect.confused]
	elif area_coziness > 20:
		default_vfx.modulate = effect_colours[effect.like]
		like_vfx.restart()
	else:
		default_vfx.modulate = effect_colours[effect.normal]
		
	default_vfx.restart()
	
func sfx_on_set() -> void:
	if area_coziness > 20:
		AudioManager.play_sfx(AudioManager.SFX.SNOWCLICK, 1.5)
	if area_coziness < 0:
		AudioManager.play_sfx(AudioManager.SFX.CONFUSED, 1.0)
		
		
		
		
		
		
