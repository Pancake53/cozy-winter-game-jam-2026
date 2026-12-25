class_name Ornament extends Sprite2D

var transition_duration : float = 1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	for notifier in get_children():
		if notifier is VisibleOnScreenNotifier2D:
			notifier.screen_entered.connect(_on_visible)

func _on_visible() -> void:
	if self_modulate.a == 0:
		self_modulate.r = 0.85
		self_modulate.g = 0.85
		
		
		var tween := get_tree().create_tween()
		tween.tween_property(self, "self_modulate:a", 1.0, transition_duration).set_delay(1.5)
