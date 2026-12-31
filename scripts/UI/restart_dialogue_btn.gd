extends TextureButton

@export var normal_colour : Color = Color.GRAY
@export var hover_colour : Color = Color.WHEAT
@export var pressed_colour : Color = Color.PINK
@export var disabled_colour : Color = Color.WEB_GRAY


func _ready() -> void:
	modulate.a = 0.0
	visible = false
	
	mouse_entered.connect(update_modulate_based_on_state)
	mouse_exited.connect(update_modulate_based_on_state)
	button_down.connect(update_modulate_based_on_state)
	button_up.connect(update_modulate_based_on_state)
	
	update_modulate_based_on_state()

func update_modulate_based_on_state() -> void:
	match get_draw_mode():
		DRAW_DISABLED:
			modulate = disabled_colour
		DRAW_PRESSED, DRAW_HOVER_PRESSED:
			modulate = pressed_colour
		DRAW_HOVER:
			modulate = hover_colour
		_:
			modulate = normal_colour

func fade_in() -> void:
	await get_tree().create_timer(5.0).timeout
	modulate.a = 0.0
	visible = true
	
	var tween = create_tween()
	
	tween.tween_property(
		self, 'modulate:a',
		1.0, 3.0
	).set_trans(Tween.TRANS_SINE)

func fade_out() -> void:
	var tween = create_tween()
	
	tween.tween_property(
		self, 'modulate:a',
		0.0, 1.0
	).set_trans(Tween.TRANS_SINE)
	await tween.finished
	visible = true
