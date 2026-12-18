class_name DecorationDropOffArea
extends Area2D

@export var category_id : int 
var occupied : bool = false
@export var marker : Marker2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !category_id:
		push_error('Not set category for :', name)
		return
		
	if !marker:
		push_error('Not set export marker for :', name)
		return
		
		
