class_name Animal extends Node2D

@export var sprite : Sprite2D 

@export var awake_sprite : Texture2D 
@export var asleep_sprite : Texture2D 
var is_awake := false
var speaking := false

enum Reaction {INTRODUCTION, POSITIVE, NEGATIVE, OUTRO}
@export var dialogues : Dictionary[Reaction, PackedStringArray] = {}

@onready var speech_bubble = $SpeechBubble

@export var speak_scale_high : Vector2 = Vector2(0.95, 1.1)
@export var speak_scale_flat : Vector2 = Vector2(1.02, 0.95)

var current_dialogue : String
var speak_tween : Tween
var word_len_for_animation : int = 3

var waiting_for_idle_animation_finished : bool = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	awake()
	
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	idle_animation()

func sleep() -> void:
	is_awake = false
	sprite.texture = asleep_sprite

func awake() -> void:
	is_awake = true
	waiting_for_idle_animation_finished = false
	sprite.texture = awake_sprite

func react(reaction : Reaction) -> void:
	
	if reaction == Reaction.INTRODUCTION:
		DialogueManager.dialogue = speech_bubble
		
	for dialogue in dialogues[reaction]:
		
		current_dialogue = dialogue
		play_speak_animation(dialogue)
		await DialogueManager.play_subtitle(dialogue)

#region Animation

func play_speak_animation(text_string : String) -> void:
	
	if speak_tween:
		if speak_tween.is_running():
			speak_tween.finished.emit()
			speak_tween.kill()
	
	var words_array = text_string.split(' ') # -> seperate by SPACES
	print_debug('Words Array: ', words_array)
	
	await speak_animation_cycle()
	
	for word in words_array:
		if current_dialogue != text_string:
			break
		if len(word) >= word_len_for_animation:
			await speak_animation_cycle()
	
func speak_animation_cycle() -> void:
	print_debug('Speak Animation Cycle Playing')
	
	if speak_tween == null or !speak_tween.is_running():
		speak_tween = create_tween()
	
	var duration : float = randf() / 5 + 0.1
	
	speak_tween.tween_property(
		sprite, 'scale',
		speak_scale_high, duration
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	speak_tween.tween_property(
		sprite, 'scale',
		speak_scale_flat, duration / 2 
		
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	speak_tween.tween_property(
		sprite, 'scale',
		Vector2(1.0, 1.0), duration / 2
		
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	await speak_tween.finished

## Handels eyes opening and closing
func idle_animation() -> void:
	if !is_awake:
		return
	if waiting_for_idle_animation_finished:
		return
		
	waiting_for_idle_animation_finished = true
	
	# closed eyes
	sprite.texture = asleep_sprite
	var duration_closed : float = randf() * 0.05 + 0.1
	await get_tree().create_timer(duration_closed).timeout
	
	
	# open eyes  
	sprite.texture = awake_sprite
	var duration_open : float = randf() * 3.0 + 1.0
	await get_tree().create_timer(duration_open).timeout
	
	waiting_for_idle_animation_finished = false
	

#endregion
