class_name DecorationItem extends TextureRect

@export var decoration_item_data : DecorationItemData
@export var new_texture : Texture2D
@export var category_id : int
@export var coziness : int
signal decoration_set(decoration : DecorationItem)
var selected : bool = false:
	set(value):
		selected = value
		set_process_input(selected)
var setted : bool = false
var current_area : DecorationDropOffArea
var parent_container : Control

enum Category {LIGHTING, FURNITURE, WALL_HANGABLES, BEDDING, WEARABLES}

func _ready() -> void:
	pass

func load_data() -> void:
	if decoration_item_data:
		category_id = decoration_item_data.category_id
		texture = decoration_item_data.texture

func _gui_input(event: InputEvent) -> void:
	if setted:
		return
	# if event is InputEventMouseMotion:
	# 	if selected and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
	# 		self.position += event.relative
	if event is not InputEventMouseMotion:
		print_debug('area 2d event: ', event)
		if event.is_action_pressed("mouse_left"):
			selected = true
			print(global_position)
			parent_container = get_parent()
			var global_position_temp = global_position
			top_level = true
			global_position = global_position_temp
			print_debug(global_position)

func _input(event) -> void:
	if not selected:
		return
	if event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			self.position += event.relative
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			print_debug(self)
			print_debug("mouse released")
			selected = false
			print_debug(get_parent())
			if current_area:
				handle_drop_off()
			else:
				handle_return()

## Reach to mouse events / when mouse on area2d
#func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
#	pass
#	# print('area 2d event: ', event)
#	# if event.is_action_pressed("mouse_left"):
#	# 	selected = true
#	# if event.is_action_released("mouse_left"):
#	# 	selected = false
#	# 	print(current_area)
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
		print_debug("area entered")
		area._debug()
		current_area = area
	
func _on_area_2d_area_exited(area: Area2D) -> void:
	if area is not DecorationDropOffArea:
		return
		
	if area.category_id == category_id:
		print_debug("area exited")
		current_area = null

#endregion

func handle_drop_off() -> void:
	top_level = false
	# Put at the decorations intendet spot
	global_position = current_area.marker.global_position
	# Emit self to remove from the UI
	print_debug("dropped off")
	setted = true
	decoration_set.emit(self)
	

func handle_return() -> void:
	top_level = false
	position = Vector2.ZERO
	reparent(parent_container)
	print_debug("returned")
	
