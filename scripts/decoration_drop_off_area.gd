class_name DecorationDropOffArea
extends Area2D

@export var category_id : int 
@export var textures: Array[Texture2D]
@export var coziness_values : Array[int]

@export var marker : Marker2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@onready var item_container: ItemContainer = %item_container
@onready var glow_sprite: Sprite2D = $Sprite2D

const DECORATION_ITEM = preload("uid://d2h7fa3itbfaj")

var selected : bool = false
var loaded : bool = true
var occupied : bool = false
var area_coziness : int = 0


signal area_selected(category_id)
signal update_coziness(category_id, area_coziness)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	remove_child(item_container)
	
	if !category_id:
		push_error('Not set category for :', name)
		return
		
	if !marker:
		push_error('Not set export marker for :', name)
		return
	
	if textures.size() == 0:
		push_warning('No textures in drop off area')
		
	if coziness_values.size() == 0:
		push_warning('No values in drop off area')
		
	if textures.size() != coziness_values.size():
		push_error('Different amount of textures and values supplied to drop_off_area, ', name)
		return
		
# Removing Keeps in memory but stops bad touchy touchy (i think)
#region Show Hide Load
		
func show_ui(_inventory : Array[DecorationItem] = []) -> void:
	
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
	var i : int = 0
	
	if textures.size() != coziness_values.size():
		push_error('Different amount of textures and values supplied to drop_off_area, ', name)
		return
	
	var all_decorations : Array[DecorationItem]
	
	for texture in textures:
		
		var new_decoration = DECORATION_ITEM.instantiate()
		new_decoration.texture = texture
		new_decoration.coziness = coziness_values[i]
		new_decoration.category_id = category_id
		
		item_container.add_item(new_decoration)
		all_decorations.append(new_decoration)
		i += 1
		
	connect_decoration_signals(all_decorations)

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
	area_coziness += decoration.coziness
	decoration.reparent(item_container.get_parent())
	#print(decoration.global_position - camera.global_position)

func add_decorations_to_container(decorations : Array[DecorationItem]) -> void:
	for decoration in decorations:
		item_container.add_item(decoration)
