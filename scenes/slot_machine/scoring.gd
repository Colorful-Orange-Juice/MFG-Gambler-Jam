extends Node

var grid : Array

# dr = delta row, dc = delta col
# dr = 1, dc = 0 means move down one row, same column
# mult determines the score multiplier for a pattern
# min tracks how many symbols are required in pattern before it can score
# dr2 = delta row, dc2 = delta col of a second leg out of the same starting symbol
# a pattern with a second leg is a shape, and min counts each leg separately
# locked marks a pattern that does nothing until its upgrade is bought
const PATTERNS = [
	{ # br-diag
		"dr": 1,
		"dc": 1,
		"mult": 3,
		"min": 3,
		"type": "diagonal"
	},
	{ # bl-diag
		"dr": 1,
		"dc": -1,
		"mult": 3,
		"min": 3,
		"type": "diagonal"
	},
	{ # down
		"dr": 1,
		"dc": 0,
		"mult": 2,
		"min": 3,
		"type": "vertical"
	},
	{ # right
		"dr": 0,
		"dc": 1,
		"mult": 2,
		"min": 3,
		"type": "horizon"
	},
	{ # v
		"dr": -1, "dc": -1,
		"dr2": -1, "dc2": 1,
		"mult": 4,
		"min": 2,
		"locked": true,
		"type": "vee"
	},
	{ # upside-down v
		"dr": 1, "dc": -1,
		"dr2": 1, "dc2": 1,
		"mult": 4,
		"min": 2,
		"locked": true,
		"type": "vee"
	},
	{ # right-pointing v
		"dr": -1, "dc": -1,
		"dr2": 1, "dc2": -1,
		"mult": 4,
		"min": 2,
		"locked": true,
		"type": "vee"
	},
	{ # left-pointing v
		"dr": -1, "dc": 1,
		"dr2": 1, "dc2": 1,
		"mult": 4,
		"min": 2,
		"locked": true,
		"type": "vee"
	}
]

var shapes_unlocked : bool = false

func get_score(g : Array[Array]) -> int:
	var score : int = 0
	grid = g
	for r in grid.size():
		for c in grid[r].size():
			var symbol = grid[r][c]
			score += score_patterns(symbol, r, c)
	
	return score

func score_patterns(s : Symbol, r : int, c: int) -> int:
	var score : int = 0
	for pattern in PATTERNS:
		if pattern.has("locked") and not shapes_unlocked:
			continue
		if symbol_scored_for_pattern(s, pattern["type"]):
			continue
		var dr = pattern["dr"]
		var dc = pattern["dc"]
		var min_symbols = pattern["min"]
		var mult = pattern["mult"]
		# start with count of 1 to account for s
		var num_symbols : int = search_for_pattern(s, r, c, dr, dc)
		
		if pattern.has("dr2"):
			var leg_two : int = search_for_pattern(s, r, c, pattern["dr2"], pattern["dc2"])
			if num_symbols >= min_symbols and leg_two >= min_symbols:
				# both legs count the starting symbol, so subtract it once
				num_symbols += leg_two - 1
			else:
				num_symbols = 0
		
		if num_symbols >= min_symbols:
			score += s.value * num_symbols * mult
			score_symbols_in_pattern(s, r, c, dr, dc, pattern["type"])
			if pattern.has("dr2"):
				score_symbols_in_pattern(s, r, c, pattern["dr2"], pattern["dc2"], pattern["type"])
	
	return score

func symbol_scored_for_pattern(s : Symbol, pattern_type : String) -> bool:
	match pattern_type:
		"diagonal":
			return s.scored_diagonal
		"vertical":
			return s.scored_vert
		"horizon":
			return s.scored_horizon
		"vee":
			return s.scored_vee
	return false

func search_for_pattern(target_symbol : Symbol, r : int, c : int, dr : int, dc : int) -> int:
	# bounds check on row
	if (r >= len(grid) or r < 0):
		return 0
	# bounds check on col
	if (c >= len(grid[r]) or c < 0):
		return 0
	var current_symbol = grid[r][c]
	# replace with symbol comparison method
	if not current_symbol.equals(target_symbol):
		return 0
	else:
		var next_r : int = r + dr
		var next_c : int = c + dc
		return 1 + search_for_pattern(target_symbol, next_r, next_c, dr, dc)

func score_symbols_in_pattern(target_symbol : Symbol,
							  r : int,
							  c : int,
							  dr : int,
							  dc : int,
							  pattern : String) -> void:
	var current_symbol : Symbol = grid[r][c]
	while current_symbol.equals(target_symbol):
		current_symbol.scored(pattern)
		var next_r : int = r + dr
		var next_c : int = c + dc
		if (next_r >= len(grid) or next_r < 0):
			return
		if (next_c >= len(grid[next_r]) or next_c < 0):
			return
		current_symbol = grid[next_r][next_c]
		r = next_r
		c = next_c
