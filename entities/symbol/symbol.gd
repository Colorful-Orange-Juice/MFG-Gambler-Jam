class_name Symbol extends Node2D

const SYMBOLS = [
	{
		"value": 1,
		"type": "cherry",
		"texture": "res://assets/slot_icons/one_tmp.png"
	},
	{
		"value": 1,
		"type": "orange",
		"texture": "res://assets/slot_icons/two_tmp.png"
	},
	{
		"value": 2,
		"type": "diamond",
		"texture": "res://assets/slot_icons/three_tmp.png"
	},
	{
		"value": 1,
		"type": "grape",
		"texture": "res://assets/slot_icons/four_tmp.png"
	},
	{
		"value": 0.5,
		"type": "cat",
		"texture": "res://assets/slot_icons/five_tmp.png"
	},
	{
		"value": 0.5,
		"type": "dog",
		"texture": "res://assets/slot_icons/six_tmp.png"
	},
	{
		"value": 2,
		"type": "crown",
		"texture": "res://assets/slot_icons/seven_tmp.png"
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
		"type": "star",
		"texture": "res://assets/slot_icons/one_tmp.png"
	}
	"""

var value : float
var type : String
@onready var sprite: Sprite2D = $Sprite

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
