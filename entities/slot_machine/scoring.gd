extends Node

var grid : Array

# dr = delta row, dc = delta col
# dr = 1, dc = 0 means move down one row, same column
# mult determines the score multiplier for a pattern
# min tracks how many symbols are required in pattern before it can score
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
	}
]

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
		if symbol_scored_for_pattern(s, pattern["type"]):
			continue
		# if symbol scored for pattern
		#	continue
		var dr = pattern["dr"]
		var dc = pattern["dc"]
		var min_symbols = pattern["min"]
		var mult = pattern["mult"]
		# start with count of 1 to account for s
		var num_symbols : int = search_for_pattern(s, r, c, dr, dc)
		if num_symbols >= min_symbols:
			score += s.value * num_symbols * mult
			score_symbols_in_pattern(s, r, c, dr, dc, pattern["type"])
	
	return score

func symbol_scored_for_pattern(s : Symbol, pattern_type : String) -> bool:
	match pattern_type:
		"diagonal":
			return s.scored_diagonal
		"vertical":
			return s.scored_vert
		"horizon":
			return s.scored_horizon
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
