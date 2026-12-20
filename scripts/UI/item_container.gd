class_name ItemContainer extends CenterContainer

var selected : bool = false
var loaded = false
@onready var h_box_container: HBoxContainer = %HBoxContainer

func add_item(decoration: DecorationItem) -> void:
	var panel_container = PanelContainer.new()
	if decoration.get_parent():
		decoration.get_parent().remove_child(decoration)
	panel_container.add_child(decoration)
	h_box_container.add_child(panel_container)

func remove_item(decoration: DecorationItem) -> void:
	for panel_container in h_box_container.get_children():
		if panel_container.get_child(0) == decoration:
			print_debug("decoration removed")
			panel_container.remove_child(decoration)
			panel_container.queue_free()
			break
		elif len(panel_container.get_children()) == 0:
			panel_container.queue_free()
			break
	
