class_name UpgradeData extends Resource

enum PATTERNS {
	HORIZONTAL,
	VERTICAL,
	DIAGONAL,
	V,
	W
}

@export var spin_speed : float
@export var columns : int
@export var rows : int
@export var max_bet : int
@export var reroll_level : int
@export var symbol_swap : bool
@export var unlocked_patterns : Dictionary = {
	PATTERNS.HORIZONTAL: true,
	PATTERNS.VERTICAL: true,
	PATTERNS.DIAGONAL: true,
	PATTERNS.V: false,
	PATTERNS.W: false
}
@export var pattern_multipliers : Dictionary = {
	PATTERNS.HORIZONTAL: 2,
	PATTERNS.VERTICAL: 2,
	PATTERNS.DIAGONAL: 3,
	PATTERNS.V: 4,
	PATTERNS.W: 5
}
@export var patterns : Array[String]
@export var payout_mul : float
@export var pattern_upgrade : bool
@export var pattern_tiers : Dictionary

func properties() -> Dictionary:
	return {
		"spin_speed": spin_speed,
		"cols" : columns,
		"rows" : rows,
		"bet" : max_bet,
		"reroll_level" : reroll_level,
		"pattern_tiers" : patterns,
		"payout_mul" : payout_mul,
	}
