class_name Symbol extends Node2D

const SYMBOLS = [
	{
		"value": 1,
		"type": "cherry",
		"texture": "res://assets/slot_icons/cherry.png"
	},
	{
		"value": 1,
		"type": "orange",
		"texture": "res://assets/slot_icons/orange.png"
	},
	{
		"value": 2,
		"type": "diamond",
		"texture": "res://assets/slot_icons/diamond.png"
	},
	{
		"value": 1,
		"type": "grape",
		"texture": "res://assets/slot_icons/grape.png"
	},
	{
		"value": 0.5,
		"type": "cat",
		"texture": "res://assets/slot_icons/cat.png"
	},
	{
		"value": 0.5,
		"type": "dog",
		"texture": "res://assets/slot_icons/dog.png"
	},
	{
		"value": 2,
		"type": "crown",
		"texture": "res://assets/slot_icons/crown.png"
	}
]
"""
	{
		"value": 0.5,
		"type": "lollipop",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "star",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "candy",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "bear",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "coin",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "11",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "mango",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "strawberry",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 0.5,
		"type": "sparkle",
		"texture": "res://assets/slot_icons/one_tmp.png"
	}
	"""

var value : float
var type : String
@onready var sprite: Sprite2D = $Sprite

var scored_diagonal : bool = false
var scored_horizon : bool = false
var scored_vert : bool = false

func randomize() -> void:
	_set_attrs(SYMBOLS.pick_random())

func set_to(idx : int) -> void:
	_set_attrs(SYMBOLS[idx])

func _set_attrs(symbol : Dictionary) -> void:
	value = symbol.value
	type = symbol.type
	sprite.texture = load(symbol.texture)

func equals(other : Symbol) -> bool:
	return type == other.type

func _to_string():
	return type

func scored(pattern_type : String) -> void:
	match pattern_type:
		"diagonal":
			scored_diagonal = true
		"horizon":
			scored_horizon = true
		"vertical":
			scored_vert = true
