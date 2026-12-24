class_name ItemContainer extends CenterContainer

@export var category_id : DecorationItem.Category;
@export var inventory_position_marker : Marker2D;

var modulate_tween : Tween
var hiding : bool = false
var loaded = false
var items_data : Array[DecorationItemData] = []
var coziness_values : Dictionary[DecorationItemData, int]
var default_coziness : int = -1



const DECORATION_ITEM = preload("uid://d2h7fa3itbfaj")

@onready var h_box_container: HBoxContainer = %HBoxContainer

signal decorations_loaded(category_id, decorations: Array[DecorationItem]);

func add_item(decoration: DecorationItem) -> void:
	var panel_container = PanelContainer.new()
	if decoration.get_parent():
		decoration.get_parent().remove_child(decoration)
	panel_container.add_child(decoration)
	h_box_container.add_child(panel_container)

func remove_item(decoration: DecorationItem) -> void:
	for panel_container in h_box_container.get_children():
		if panel_container.get_child(0) == decoration:
			#print_debug("decoration removed")
			panel_container.remove_child(decoration)
			panel_container.queue_free()
			break
		elif len(panel_container.get_children()) == 0:
			panel_container.queue_free()
			break
	
func hide_ui() -> void:
	hiding = true
	#print_debug('Hiding UI, name: ', name)
	
	#if modulate_tween:
	#	modulate_tween.kill()
		
	modulate_tween = create_tween()
	
	
	modulate_tween.tween_property(
		self, 'modulate:a',
		0.0, 0.3
	)
	#print_debug(name, ' Hide_UI got this far')
	await modulate_tween.finished
	
	self.visible = false
	hiding = false
	#print_debug(name, ' Hide Finished')

func show_ui() -> void:
	#print_debug('Showing UI, hiding: ', hiding, ', name: ', name)
	#if visible:
	#	return
		
	#add_child(item_container)
	if hiding:
		modulate_tween.finished.emit()
		modulate_tween.kill()
		#await get_tree().create_timer(0.1).timeout
		
	visible = true
	#print_debug(name, ' is Visible')
	
	modulate.a = 0.0
	modulate_tween = create_tween()
	modulate_tween.tween_property(
		self, 'modulate:a',
		1.0, 0.3
	)
	
	if loaded:
		return
		
	if inventory_position_marker:
		global_position = inventory_position_marker.global_position
	load_decorations_data()

func load_decorations_data() -> void:
	print(Inventory.itemsByCategory)
	items_data.assign(Inventory.itemsByCategory[category_id])
	var all_decorations : Array[DecorationItem]
	for item in items_data:
		all_decorations.append(load_decoration(item))
	
	decorations_loaded.emit(category_id, all_decorations)
	
	loaded = true
	
func load_decoration(item : DecorationItemData) -> DecorationItem:
	#print("loading item")
	var new_decoration : DecorationItem = DECORATION_ITEM.instantiate()
	new_decoration.decoration_item_data = item
	if coziness_values.has(item):
		new_decoration.coziness = coziness_values[item]
	else:
		new_decoration.coziness = default_coziness
	new_decoration.load_data()
	add_item(new_decoration)
	new_decoration.decoration_set.connect(_on_decoration_set)
	return new_decoration

func _on_decoration_set(decoration: DecorationItem, _area : DecorationDropOffArea):
	remove_item(decoration)
	get_parent().add_child(decoration)
