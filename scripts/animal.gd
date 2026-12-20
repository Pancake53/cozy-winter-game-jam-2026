class_name Animal extends Node2D

@export var sprite : Sprite2D 

@export var awake_sprite : Texture2D 
@export var asleep_sprite : Texture2D 
var is_awake := false

enum Reaction {INTRODUCTION, POSITIVE, NEGATIVE, OUTRO}
@export var dialogues : Dictionary[Reaction, PackedStringArray] = {}
@onready var speech_bubble = $SpeechBubble
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	awake()
	
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func sleep() -> void:
	is_awake = false
	sprite.texture = asleep_sprite

func awake() -> void:
	is_awake = true
	sprite.texture = awake_sprite

func react(reaction : Reaction) -> void:
	if reaction == Reaction.INTRODUCTION:
		DialogueManager.dialogue = speech_bubble
	for dialogue in dialogues[reaction]:
		
		await DialogueManager.play_subtitle(dialogue)
