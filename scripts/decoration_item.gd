extends TextureRect
class_name DecorationItem

@export var texture : Texture2D
@export var category_id : int
signal decoration_set()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.relative.is_zero_approx():
			return
		
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			self.position += event.relative
