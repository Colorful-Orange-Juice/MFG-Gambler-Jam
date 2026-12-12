class_name UpgradeData extends Resource

enum PATTERNS {
	HORIZONTAL = 1,
	VERTICAL = 2,
	DIAGONAL = 3,
	V = 4,
	W = 5
}

@export var spin_speed : float
@export var columns : int
@export var rows : int
@export var max_bet : int
@export var reroll_level : int
@export var symbol_swap : bool
@export var payout_mul : float
@export var pattern_tiers : Dictionary[PATTERNS, int]
## represents daily payout for autoslot
@export var autoslot : int

func properties() -> Dictionary:
	return {
		"spin_speed": spin_speed,
		"cols" : columns,
		"rows" : rows,
		"bet" : max_bet,
		"reroll_level" : reroll_level,
		"pattern_tiers" : pattern_tiers,
		"payout_mul" : payout_mul,
	}
