class_name Symbol extends Node2D

var symbol_data: SymbolData

var value : float
var type : String
@onready var sprite: Sprite2D = $Sprite

var scored_diagonal : bool = false
var scored_horizon : bool = false
var scored_vert : bool = false
var scored_vee : bool = false

func randomize() -> void:
	_set_attrs(symbol_data.SYMBOLS.pick_random())

func set_to(idx : int, set_texture : bool = true) -> void:
	_set_attrs(symbol_data.SYMBOLS[idx], set_texture)

func _set_attrs(symbol : Dictionary, set_texture : bool = true) -> void:
	value = symbol.value
	type = symbol.type
	
	if (set_texture):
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
		"vee":
			scored_vee = true
