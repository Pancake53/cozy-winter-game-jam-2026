class_name DecorationDropOffArea
extends Area2D


@export var category_id : DecorationItem.Category 
@export var coziness_values : Dictionary[DecorationItemData, int]
@export var default_coziness : int = -1
@export var items_data : Array[DecorationItemData]
@export var inventory_position_marker : Marker2D

@export var marker : Marker2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@export var item_container: ItemContainer 
@onready var glow_sprite: Sprite2D = $Sprite2D

const DECORATION_ITEM = preload("uid://d2h7fa3itbfaj")

var occupied : bool = false
var area_coziness : int = 0
var placed_decoration_item : DecorationItem
var styleboxes : Dictionary[DecorationItem.Category, StyleBox] = {
	
}

signal area_selected(category_id)
signal update_coziness(category_id, area_coziness)
signal decorations_loaded(category_id: DecorationItem.Category, decorations: Array[DecorationItem])


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	
	
	if category_id == null:
		push_error('Not set category for: ', name)
		return
		
	if !marker:
		push_error('Not set export marker for: ', name)
		return
	
	if items_data.size() == 0:
		push_warning('No items data in drop off area')
		
	if coziness_values.size() == 0:
		push_warning('No values in drop off area')
	var full_opacity := glow_sprite.self_modulate.a
	var tween = get_tree().create_tween().set_loops()
	var flashing_duration := 5.0
	tween.tween_property(glow_sprite, "self_modulate:a", 0.0, flashing_duration/2)
	tween.tween_property(glow_sprite, "self_modulate:a", full_opacity, flashing_duration/2)
		
# Removing Keeps in memory but stops bad touchy touchy (i think)
#region Show Hide Load
		
func show_ui(_inventory : Array[DecorationItem] = []) -> void:
	print("showing ui")
	if inventory_position_marker:
		item_container.global_position = inventory_position_marker.global_position
	#add_child(item_container)
	item_container.visible = true
	item_container.process_mode = Node.PROCESS_MODE_PAUSABLE
	item_container.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(
		item_container, 'modulate:a',
		1.0, 0.5
	).from_current()
	if item_container.loaded:
		return

	load_decorations_data()
	
	
	
func load_decorations_data() -> void:
	print(Inventory.itemsByCategory)
	items_data.assign(Inventory.itemsByCategory[category_id])
	var all_decorations : Array[DecorationItem]
	for item in items_data:
		all_decorations.append(load_decoration(item))
	
	decorations_loaded.emit(category_id, all_decorations)
	
	item_container.loaded = true
	
func load_decoration(item : DecorationItemData) -> DecorationItem:
	print("loading item")
	var new_decoration : DecorationItem = DECORATION_ITEM.instantiate()
	new_decoration.decoration_item_data = item
	if coziness_values.has(item):
		new_decoration.coziness = coziness_values[item]
	else:
		new_decoration.coziness = default_coziness
	new_decoration.load_data()
	item_container.add_item(new_decoration)
	return new_decoration

func hide_ui() -> void:
	var tween = create_tween()
	
	tween.tween_property(
		item_container, 'modulate:a',
		0.0, 0.3
	).from_current()
	
	await tween.finished
	item_container.visible = false
	item_container.process_mode = Node.PROCESS_MODE_DISABLED

func disconnect_decoration_signals(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		decoration.decoration_set.disconnect(_on_decoration_set)

func connect_decoration_signals(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		decoration.decoration_set.connect(_on_decoration_set)

#endregion


#region Input

## Am i rardet for using this who knows -> it seems to work tho
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseMotion:
		if item_container and !item_container.selected:
			hover_animation()
	if event.is_action_pressed("mouse_left"):
		get_viewport().set_input_as_handled()
		handle_selection()

func handle_selection() -> void:
	item_container.selected = !item_container.selected
	if item_container.selected:
		area_selected.emit(category_id)
		show_ui()
	else:
		unselect()

# Called from den class also
func unselect() -> void:
	hide_ui()
	item_container.selected = false
	

#endregion

#region Animation

func hover_animation() -> void:
	pass

func select_animation() -> void:
	print_debug('Hovering over')

#endregion

func _debug() -> void:
	print_debug('Area Position: ', position)
	print_debug('Hitbox Position: ', collision_shape.position)
	



func _on_decoration_set(decoration : DecorationItem, area : DecorationDropOffArea) -> void:
	if area != self:
		return
	item_container.remove_item(decoration)
	area_coziness = decoration.coziness
	item_container.get_parent().add_child(decoration)
	
	if occupied:
		connect_decoration_signals([load_decoration(placed_decoration_item.decoration_item_data)])
		placed_decoration_item.queue_free()
	update_coziness.emit(category_id, area_coziness)
	placed_decoration_item = decoration
	occupied = true
	#print(decoration.global_position - camera.global_position)

func add_decorations_to_container(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		item_container.add_item(decoration)
