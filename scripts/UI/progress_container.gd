extends PanelContainer

@onready var progress_bar: TextureProgressBar = %ProgressBar

const PROGRESS_BG_COMPLETE = preload("uid://cj6ghsne1504k")
const PROGRESS_BG_HAPPY = preload("uid://23u0q3fwmjma")
const PROGRESS_BG_SAD = preload("uid://0qxlkftf1kpk")

var tween : Tween
var progress_fill_speed_per_second : float = 30.0

enum State {SAD, HAPPY, COMPLETE}
var curr_state : State = State.SAD
var original_scale : Vector2

func _ready() -> void:
	progress_bar.texture_under = PROGRESS_BG_SAD
	original_scale = scale

func update_progress(value : int) -> void:
	if tween:
		if tween.is_running():
			tween.kill()
	
	var duration : float =  abs(value - progress_bar.value) / progress_fill_speed_per_second 
	if duration <= 0.0:
		return
	tween = create_tween()
	tween.tween_property(
		progress_bar, 'value',
		value, duration
		
	).set_trans(Tween.TRANS_SINE)
	
	# Change Under
	change_state(value)
	
func change_state(value : int) -> void:
	match curr_state:
		
		State.SAD:
			if value >= 50.0:
				curr_state = State.HAPPY
				progress_bar.texture_under = PROGRESS_BG_HAPPY
				juice_animation()
		
		State.HAPPY:
			if value < 50.0:
				curr_state = State.SAD
				progress_bar.texture_under = PROGRESS_BG_SAD
				
				
			elif value >= 100.0:
				curr_state = State.COMPLETE
				progress_bar.texture_under = PROGRESS_BG_COMPLETE
				juice_animation()
				
				
func juice_animation() -> void:
	var tween2 = create_tween()
	
	tween2.tween_property(
		self, 'scale',
		original_scale.x * Vector2(0.9, 1.1),
		0.2
	).set_trans(Tween.TRANS_CUBIC)
	
	tween2.tween_property(
		self, 'scale',
		original_scale.x * Vector2(1.02, 0.9),
		0.3
	)
	
	tween2.tween_property(
		self, 'scale',
		original_scale.x * Vector2(0.95, 1.025),
		0.4
	)
	
	tween2.tween_property(
		self, 'scale',
		original_scale.x * Vector2(1.01, 0.95),
		0.5
	)
	
	tween2.tween_property(
		self, 'scale',
		original_scale.x * Vector2(1, 1),
		0.6
	)
