extends PanelContainer

@onready var progress_bar: ProgressBar = %ProgressBar

func update_progress(value : int) -> void:
	progress_bar.value = value
