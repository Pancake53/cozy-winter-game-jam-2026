extends TextureRect
class_name DecorationItem

@export var new_texture : Texture2D
@export var category_id : int
signal decoration_set()
var selected : bool = false
var current_area : DecorationDropOffArea

#func _gui_input(event: InputEvent) -> void:
#	if event is InputEventMouseMotion:
#		if event.relative.is_zero_approx():
#			return
#		
#		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
#			self.position += event.relative

## Reach to mouse events / when mouse on area2d
func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	print_debug('area 2d event: ', event)
	if event.is_action_pressed("mouse_left"):
		selected = true
	if event.is_action_released("mouse_left"):
		selected = false
		if current_area:
			handle_drop_off()
		
	if event is InputEventMouseMotion and selected:
		if event.relative.is_zero_approx():
			return
			
		self.position += event.relative
			
	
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
	if area is not DecorationDropOffArea:
		return
		
	if area.category_id == category_id:
		current_area = area
	
func _on_area_2d_area_exited(area: Area2D) -> void:
	if area is not DecorationDropOffArea:
		return
		
	if area.category_id == category_id:
		current_area = area

#endregion

func handle_drop_off() -> void:
	# Put at the decorations intendet spot
	global_position = current_area.marker.global_position
	# Emit self to remove from the UI
	decoration_set.emit(self)
