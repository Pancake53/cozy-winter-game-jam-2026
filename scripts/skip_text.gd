class_name SkipText extends Control

@onready var opening_animation : OpeningAnimation = %"Opening Animation"
# Called when the node enters the scene tree for the first time.
var fade_in_tween : Tween
var fade_out_tween : Tween
@onready var max_opacity : float = modulate.a

func _ready() -> void:
	visible = false
	modulate.a = 0.0
	opening_animation.opening_animation_finished.connect(delete_self)
	

func _input(event: InputEvent) -> void:
	if opening_animation.animation_has_started and event is InputEventMouseButton or event is InputEventKey:
		if fade_in_tween and fade_in_tween.is_running():
			return
		if fade_out_tween and fade_out_tween.is_running():
			fade_out_tween.stop()
		
		visible = true
		fade_in_tween = create_tween()
		fade_in_tween.tween_property(self, "modulate:a", max_opacity, 0.3)
		var this_tween = fade_in_tween
		
		await fade_in_tween.finished
		
		if this_tween != fade_in_tween:
			return
		
		fade_out()

func fade_out():
	fade_out_tween = create_tween()
	fade_out_tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await fade_out_tween.finished
	visible = false

func delete_self():
	await fade_out()
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
