extends Node

var items_locations : Array[String] = [
	
]
@onready var items : Array[DecorationItemData] = [
	load("res://resources/decoration_items_data/bedding/blue_rug.res"),
	load("res://resources/decoration_items_data/bedding/green_rug.res"),
	load("res://resources/decoration_items_data/bedding/orange_berry_ver_rug.res"),
	load("res://resources/decoration_items_data/bedding/orange_rug.res"),
	load("res://resources/decoration_items_data/bedding/purple_rug.res"),
	load("res://resources/decoration_items_data/bedding/red_rug.res"),
	
	load("res://resources/decoration_items_data/furniture/acorn_jar.res"),
	load("res://resources/decoration_items_data/furniture/alarm_clock.res"),
	load("res://resources/decoration_items_data/furniture/blueberry_jar.res"),
	load("res://resources/decoration_items_data/furniture/blue_table_bedside.res"),
	load("res://resources/decoration_items_data/furniture/books.res"),
	load("res://resources/decoration_items_data/furniture/branch_jar.res"),
	load("res://resources/decoration_items_data/furniture/chest_bedside.res"),
	load("res://resources/decoration_items_data/furniture/flower_jar.res"),
	load("res://resources/decoration_items_data/furniture/green_bedside.res"),
	load("res://resources/decoration_items_data/furniture/pink_closed_bedside.res"),
	load("res://resources/decoration_items_data/furniture/pink_open_bedside.res"),
	load("res://resources/decoration_items_data/furniture/rock_jar.res"),
	
	load("res://resources/decoration_items_data/lighting/candles.res"),
	load("res://resources/decoration_items_data/lighting/lamp.res"),
	load("res://resources/decoration_items_data/lighting/lit_christmas_lights.res"),
	load("res://resources/decoration_items_data/lighting/lit_flower_lights.res"),
	load("res://resources/decoration_items_data/lighting/lit_snow_lights.res"),
	#load("res://resources/decoration_items_data/lighting/unlit_christmas_lights.res"),
	#load("res://resources/decoration_items_data/lighting/unlit_flower_lights.res"),
	#load("res://resources/decoration_items_data/lighting/unlit_snow_lights.res"),
	
	load("res://resources/decoration_items_data/wall_hangables/bird_frame.res"),
	load("res://resources/decoration_items_data/wall_hangables/butterfly_frame.res"),
	load("res://resources/decoration_items_data/wall_hangables/flowers_frame.res"),
	load("res://resources/decoration_items_data/wall_hangables/rabbit_frame.res"),
	load("res://resources/decoration_items_data/wall_hangables/tree_frame.res"),
	
	load("res://resources/decoration_items_data/wearables/blue_cover.res"),
	load("res://resources/decoration_items_data/wearables/blue_hat.res"),
	load("res://resources/decoration_items_data/wearables/blue_ribbon.res"),
	load("res://resources/decoration_items_data/wearables/green_cover.res"),
	load("res://resources/decoration_items_data/wearables/green_hat.res"),
	load("res://resources/decoration_items_data/wearables/green_ribbon.res"),
	load("res://resources/decoration_items_data/wearables/red_cover.res"),
	load("res://resources/decoration_items_data/wearables/red_hat.res"),
	load("res://resources/decoration_items_data/wearables/red_ribbon.res"),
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
