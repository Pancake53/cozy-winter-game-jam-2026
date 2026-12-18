extends CenterContainer

@onready var h_box_container: HBoxContainer = %HBoxContainer

func add_item(decoration: TextureRect) -> void:
	var panel_container = PanelContainer.new()
	panel_container.add_child(decoration)
	h_box_container.add_child(panel_container)

func remove_item() -> void:
	pass
