class_name Symbol extends Node2D

@export var upgrade_data : UpgradeData = preload("uid://bjkaq3byvgw6d")

const W : int = UpgradeData.PATTERNS.W
const V : int = UpgradeData.PATTERNS.V
const HORIZONTAL : int = UpgradeData.PATTERNS.HORIZONTAL
const VERTICAL : int = UpgradeData.PATTERNS.VERTICAL
const DIAGONAL : int = UpgradeData.PATTERNS.DIAGONAL

var symbol_data: SymbolData

var value : float
var type : String
@onready var sprite: Sprite2D = $Sprite

var scored_diagonal : bool = false
var scored_horizon : bool = false
var scored_vert : bool = false
var scored_v : bool = false
var scored_w : bool = false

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

func scored(pattern_type : int) -> void:
	match pattern_type:
		DIAGONAL:
			scored_diagonal = true
		HORIZONTAL:
			scored_horizon = true
		VERTICAL:
			scored_vert = true
		V:
			scored_v = true
		W:
			scored_w = true
