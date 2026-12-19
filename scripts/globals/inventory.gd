extends Node

@onready var items : Array[DecorationItemData] = [
	load("res://resources/decoration_items_data/new_resource.res")
]

var itemsByCategory : Dictionary[DecorationItem.Category, Array] = {
	DecorationItem.Category.LIGHTING: [],
	DecorationItem.Category.FURNITURE: [],
	DecorationItem.Category.WALL_HANGABLES: [],
	DecorationItem.Category.BEDDING: [],
	DecorationItem.Category.WEARABLES: [],
}

func _ready() -> void:
	for item in items:
		itemsByCategory[item.category_id].append(item)
