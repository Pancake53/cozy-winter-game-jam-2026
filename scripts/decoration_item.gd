class_name DecorationItem extends Control

@export var texture_rect : TextureRect
@export var decoration_item_data : DecorationItemData
@export var new_texture : Texture2D
@export var category_id : int
@export var coziness : int

signal decoration_set(decoration : DecorationItem, area : DecorationDropOffArea)
var selected : bool = false:
	set(value):
		selected = value
		set_process_input(selected)
var setted : bool = false
var current_area : DecorationDropOffArea
var parent_container : Control
var inventory_size : Vector2
var inventory_scale : Vector2
var sfx : AudioManager.SFX

enum Category {LIGHTING, FURNITURE, WALL_HANGABLES, BEDDING, WEARABLES}
enum Subcategory {NONE, COVER, HAT, WALL_LIGHT, FLOOR_LIGHT}

enum DefaultComfiness {LIKED=60, NEUTRAL=10, DISLIKED=-40}

func _ready() -> void:
	pass

func load_data() -> void:
	if decoration_item_data:
		#print_debug("new item")
		category_id = decoration_item_data.category_id
		texture_rect.texture = decoration_item_data.texture
		sfx = decoration_item_data.sfx
		match category_id:
			DecorationItem.Category.WEARABLES:
				z_index = 300
			DecorationItem.Category.BEDDING:
				z_index = 200	
				custom_minimum_size.x *= 2
				texture_rect.custom_minimum_size.x *= 2
		#print_debug(decoration_item_data.size_multiplier)
		#print_debug(scale)

		
func _gui_input(event: InputEvent) -> void:
	if setted:
		return
	# if event is InputEventMouseMotion:
	# 	if selected and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
	# 		self.position += event.relative
	if event is not InputEventMouseMotion:
		#print_debug('area 2d event: ', event)
		if event.is_action_pressed("mouse_left"):
			inventory_size = texture_rect.size
			inventory_scale = texture_rect.scale
			selected = true
			#print_debug(global_position)
			parent_container = get_parent()
			var global_position_temp = global_position
			top_level = true
			texture_rect.size = texture_rect.texture.get_size()
			texture_rect.scale = decoration_item_data.size_multiplier
			global_position = global_position_temp
			
			#print_debug(global_position)

func _input(event) -> void:
	if not selected:
		return
	if event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			self.position += event.relative / get_viewport().get_camera_2d().zoom
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			#print_debug(self)
			#print_debug("mouse released")
			selected = false
			#print_debug(get_parent())
			if current_area:
				handle_drop_off(current_area)
			else:
				handle_return()

## Reach to mouse events / when mouse on area2d
#func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
#	pass
#	# print_debug('area 2d event: ', event)
#	# if event.is_action_pressed("mouse_left"):
#	# 	selected = true
#	# if event.is_action_released("mouse_left"):
#	# 	selected = false
#	# 	print_debug(current_area)
#	# 	if current_area:
#	# 		handle_drop_off()
#		
#	# if event is InputEventMouseMotion and selected:
#	# 	if event.relative.is_zero_approx():
#	# 		return
#			
#	# 	self.position += event.relative
#			
#	
#region Animation / Polish

func _on_area_2d_mouse_entered() -> void:
	# perhaps some animation or some feedback
	pass # Replace with function body.

func _on_area_2d_mouse_exited() -> void:
	# back to normal
	pass # Replace with function body.

#endregion

#region Area on Area handling
func _on_area_2d_area_entered(area: Area2D) -> void:
	#print_debug('areas collide')
	if area is not DecorationDropOffArea:
		return
		
	if area.category_id == category_id:
		#print_debug("area entered")
		area._debug()
		current_area = area
	
func _on_area_2d_area_exited(area: Area2D) -> void:
	if area is not DecorationDropOffArea:
		return
		
	if area.category_id == category_id:
		#print_debug("area exited")
		current_area = null

#endregion

func handle_drop_off(area : DecorationDropOffArea) -> void:
	AudioManager.play_sfx(sfx, 1.0)
	top_level = false
	# Put at the decorations intendet spot
	var marker : Marker2D = current_area.get_marker(decoration_item_data)
	
	var final_position := marker.global_position + decoration_item_data.offset
	
	var final_scale := texture_rect.scale * marker.scale
	print_debug("curr scale, marker scale, final scale: ", texture_rect.scale, marker.scale, final_scale)
	var final_rotation := marker.global_rotation
	# Emit self to remove from the UI
	#print_debug("dropped off")
	setted = true
	
	global_position = final_position
	texture_rect.scale = final_scale
	rotation = final_rotation
	decoration_set.emit(self, area, global_position)
	
	
	#get_tree().current_scene.get_node("/root/main/SoundPlayer").play(0)
	

func handle_return() -> void:
	print_debug(
		'handling return'
	)
	top_level = false
	position = Vector2.ZERO
	reparent(parent_container)
	#print_debug("returned")
	restore_inventory_state()
	#texture_rect.scale = Vector2.ONE	

func restore_inventory_state() -> void:
	top_level = false
	texture_rect.size = inventory_size
	texture_rect.scale = inventory_scale
	position = Vector2.ZERO
	setted = false
	
