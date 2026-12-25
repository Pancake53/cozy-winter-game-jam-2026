extends Resource
class_name DecorationItemData

@export var texture : Texture2D
@export var category_id : DecorationItem.Category
@export var size_multiplier : Vector2 = 0.3 * Vector2.ONE
@export var offset : Vector2 = Vector2.ZERO
@export var sfx : AudioManager.SFX = AudioManager.SFX.GROUND
@export var subcategory_id : DecorationItem.Subcategory = DecorationItem.Subcategory.NONE
