extends Node

const CLICK_SFX = preload("uid://b1tmsixpnnx7g")
const CLOTH_SFX = preload("uid://cu4rfmbfxk3cm")
const CONFUSED_SFX = preload("uid://88sgkv2ktx7d")
const GLASS_SFX = preload("uid://dw75nn2i7kovc")
const GROUND_SFX = preload("uid://btlb0q4hxuo2f")
const SNOWCLICK_SFX = preload("uid://uoyrqm7sv5jm")
const WIND_SFX = preload("uid://irft4ndfm67h")

enum SFX {CLICK, CLOTH, CONFUSED, GLASS, GROUND, SNOWCLICK, WIND}

@onready var sfx_dict : Dictionary[SFX, AudioStream] = {
	SFX.CLICK : CLICK_SFX,
	SFX.CLOTH : CLOTH_SFX, 
	SFX.CONFUSED : CONFUSED_SFX, 
	SFX.GLASS : GLASS_SFX, 
	SFX.GROUND : GROUND_SFX, 
	SFX.SNOWCLICK : SNOWCLICK_SFX, 
	SFX.WIND : WIND_SFX, 
	#SFX. : , 
	#SFX. : , 
}

var sfx_player : AudioStreamPlayer:
	set(value):
		sfx_player = value
		sfx_base_volume = sfx_player.volume_linear
var music_player : AudioStreamPlayer:
	set(value):
		music_player = value
		music_base_volume = music_player.volume_linear

var music_base_volume : float
var sfx_base_volume : float

func play_music(track : AudioStream, play_value : float = 0.0) -> void:
	print_debug(' --- TRACK CHANGED --- ')
	print_debug('Playing Track: ', track)
	if music_player.playing:
		var tween = get_tree().create_tween()
		tween.tween_property(
			music_player, "volume_linear", 
			0.0, 1.0
		)
		await tween.finished
	music_player.stop()
	music_player.stream = track
	music_player.play(play_value)
	
	
	var fade_in_tween = get_tree().create_tween()
	fade_in_tween.tween_property(
		music_player, "volume_linear", 
		music_base_volume, 1.0
	)
	
func play_sfx(sound : SFX, volume_linear : float) -> void:
	
	sfx_player.volume_linear = sfx_base_volume * volume_linear
	sfx_player.pitch_scale = randf_range(0.8, 1.5)
	sfx_player.stream = sfx_dict[sound]
	sfx_player.play()
