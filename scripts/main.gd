extends Node2D


enum STATE {MAIN_MENU, FIRST_DEN}

var current_state : STATE = STATE.MAIN_MENU

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_main_menu_play_pressed() -> void:
	current_state = STATE.FIRST_DEN
	
