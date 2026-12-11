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
