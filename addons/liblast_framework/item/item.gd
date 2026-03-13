## Abstract class for defining all possible items in the game: weapons, ammo, keys, tools, food, collectibles etc.
@abstract class_name Item
extends Resource

enum Type {GENERIC, TOOL, WEAPON, AMMUNITION, KEY, POWERUP, COSMETIC, VALUABLE, COLLECTIBLE}

var item_name: String
var item_type: Type = Type.GENERIC

var model_scene: PackedScene

var preview_image: Image
var pickup_scene_path: String
var use_scene_path: String

var item_weight_kg: float
