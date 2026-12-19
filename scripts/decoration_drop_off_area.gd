class_name DecorationDropOffArea
extends Area2D


@export var category_id : DecorationItem.Category 
@export var coziness_values : Dictionary[DecorationItemData, int]
@export var items_data : Array[DecorationItemData]

@export var marker : Marker2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@onready var item_container: ItemContainer = %item_container
@onready var glow_sprite: Sprite2D = $Sprite2D

const DECORATION_ITEM = preload("uid://d2h7fa3itbfaj")

var selected : bool = false
var loaded : bool = false
var occupied : bool = false
var area_coziness : int = 0
var placed_decoration_item : DecorationItem
var styleboxes : Dictionary[DecorationItem.Category, StyleBox] = {
	
}

signal area_selected(category_id)
signal update_coziness(category_id, area_coziness)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	remove_child(item_container)
	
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
		
# Removing Keeps in memory but stops bad touchy touchy (i think)
#region Show Hide Load
		
func show_ui(_inventory : Array[DecorationItem] = []) -> void:
	print("showing ui")
	add_child(item_container)
		
	item_container.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(
		item_container, 'modulate:a',
		1.0, 0.5
	)
	if loaded:
		return

	load_decorations()
	
	
func load_decorations() -> void:
	print(Inventory.itemsByCategory)
	items_data.assign(Inventory.itemsByCategory[category_id])
	var all_decorations : Array[DecorationItem]
	for item in items_data:
		print("loading item")
		item.get_rid()
		var new_decoration : DecorationItem = DECORATION_ITEM.instantiate()
		new_decoration.decoration_item_data = item
		new_decoration.coziness = coziness_values[item]
		new_decoration.load_data()
		item_container.add_item(new_decoration)
		all_decorations.append(new_decoration)
		
	connect_decoration_signals(all_decorations)
	loaded = true

func hide_ui() -> void:
	var tween = create_tween()
	
	tween.tween_property(
		item_container, 'modulate:a',
		0.0, 0.3
	)
	
	await tween.finished
	remove_child(item_container)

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
		if !selected:
			hover_animation()
	if event.is_action_pressed("mouse_left"):
		handle_selection()

func handle_selection() -> void:
	selected = !selected
	if selected:
		show_ui()
	else:
		unselect()

# Called from den class also
func unselect() -> void:
	hide_ui()
	selected = false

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
	



func _on_decoration_set(decoration : DecorationItem) -> void:
	if occupied:
		item_container.add_item(placed_decoration_item)
	area_coziness = decoration.coziness
	decoration.reparent(item_container.get_parent())
	update_coziness.emit(category_id, area_coziness)
	placed_decoration_item = decoration
	occupied = true
	#print(decoration.global_position - camera.global_position)

func add_decorations_to_container(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		item_container.add_item(decoration)
