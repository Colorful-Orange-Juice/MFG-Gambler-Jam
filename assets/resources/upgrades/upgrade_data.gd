class_name UpgradeData extends Resource

enum PATTERNS {
	NONE = 0,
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
		"payout_mul" : payout_mul,
		"pattern_tiers" : pattern_tiers,
		"autoslot": autoslot
	}

func replace_upgrades(data : Dictionary) -> void:
	if data.has("spin_speed"):
		spin_speed = data["spin_speed"]
	if data.has("cols"):
		columns = data["cols"]
	if data.has("rows"):
		rows = data["rows"]
	if data.has("bet"):
		max_bet = data["bet"]
	if data.has("reroll_level"):
		reroll_level = data["reroll_level"]
	if data.has("payout_mul"):
		payout_mul = data["payout_mul"]
	if data.has("pattern_tiers"):
		pattern_tiers = data["pattern_tiers"]
	if data.has("autoslot"):
		autoslot = data["autoslot"]
