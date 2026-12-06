extends Node

var grid : Array

# need to track if a symbol is already scored for a pattern
# [1, 1, 1, 1] should only score once for all four 1s
# current algo will count the four 1s and then move to the next column and count
# the next three ones over again
# current planned approach is to keep track of symbols being scored for a pattern
# inside of the symbol nodes
# ...
# if symbol scored for pattern
#     continue
# ...
#var scored : Array

# dr = delta row, dc = delta col
# dr = 1, dc = 0 means move down one row, same column
# mult determines the score multiplier for a pattern
# min tracks how many symbols are required in pattern before it can score
const PATTERNS = [
	{ # br-diag
		"dr": 1,
		"dc": 1,
		"mult": 3,
		"min": 3
	},
	{ # bl-diag
		"dr": 1,
		"dc": -1,
		"mult": 3,
		"min": 3
	},
	{ # down
		"dr": 1,
		"dc": 0,
		"mult": 2,
		"min": 3
	},
	{ # right
		"dr": 0,
		"dc": 1,
		"mult": 2,
		"min": 3
	}
]

func get_score(g : Array[Array]) -> int:
	var score : int = 0
	grid = g
	for r in len(grid):
		for c in len(grid[r]):
			var symbol = grid[r][c]
			score += score_patterns(symbol, r, c)
	
	return score

func score_patterns(s, r : int, c: int) -> int:
	var score : int = 0
	# replace with value stored in symbol node
	var symbol_value : int = 1
	for pattern in PATTERNS:
		# if symbol scored for pattern
		#	continue
		var dr = pattern["dr"]
		var dc = pattern["dc"]
		var min_symbols = pattern["min"]
		var mult = pattern["mult"]
		# start with count of 1 to account for s
		var num_symbols : int = search_for_pattern(s, r, c, dr, dc)
		if num_symbols >= min_symbols:
			score += symbol_value * num_symbols * mult
	
	return score

func search_for_pattern(target_symbol, r, c, dr, dc) -> int:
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
