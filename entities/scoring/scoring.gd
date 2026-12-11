extends Node

const W_PATTERN : Array[Array] = [[0,0], [1, 1], [0, 2], [1, 3], [0, 4]]
const V_PATTERN : Array[Array] = [[0,0], [1, 1], [2, 2], [1, 3], [0, 4]]
const MIN_SYMBOLS : int = 3

@export var upgrade_data : UpgradeData
var grid : Array
var symbol : Symbol
var row : int
var col : int

func get_score(g : Array[Array]) -> int:
	var score : int = 0
	grid = g
	for r in grid.size():
		for c in grid[r].size():
			row = r
			col = c
			symbol = grid[r][c]
			score += score_patterns()
	
	return score

# score patterns in tiered order:
# check first pattern in a tier and then continue if not found
# continue to the next pattern in a tier if the current pattern is not unlocked
# 1. W -> V -> diagonals
# 2. horizon
# 3. vertical
func score_patterns() -> int:
	var score : int = 0
	if not symbol_scored_for_pattern(upgrade_data.PATTERNS.DIAGONAL):
		score += score_diagonal()
	if not symbol_scored_for_pattern(upgrade_data.PATTERNS.HORIZONTAL):
		score += score_horizontal()
	if not symbol_scored_for_pattern(upgrade_data.PATTERNS.VERTICAL):
		score += score_vertical()
	
	return score

func score_diagonal() -> int:
	var score : int = 0
	if upgrade_data.unlocked_patterns[upgrade_data.PATTERNS.W]:
		score += score_static_pattern(W_PATTERN, upgrade_data.PATTERNS.W)
	if score == 0 and upgrade_data.unlocked_patterns[upgrade_data.PATTERNS.V]:
		score += score_static_pattern(V_PATTERN, upgrade_data.PATTERNS.V)
	if score == 0 and upgrade_data.unlocked_patterns[upgrade_data.PATTERNS.DIAGONAL]:
		score += score_dynamic_pattern(1, 1, upgrade_data.PATTERNS.DIAGONAL)
		score += score_dynamic_pattern(1, -1, upgrade_data.PATTERNS.DIAGONAL)		
	return score

func score_static_pattern(pattern : Array[Array], mult : int) -> int:
	var score : int = 0
	var inverted : Array = []
	for p in pattern:
		inverted.append([p[0] * -1, p[1]])
	var num_symbols = len(pattern)
	
	if pattern_found(pattern):
		score += symbol.value * num_symbols * mult
	if pattern_found(inverted):
		score += symbol.value * num_symbols * mult
	
	return score

func pattern_found(pattern : Array[Array]) -> bool:
	for offset in pattern:
		var offset_r : int = row + offset[0]
		var offset_c : int = col + offset[1]
		if offset_r > len(grid) or offset_r < 0 or offset_c > len(grid[row]) or offset_c < 0:
			return false
		var offset_symbol : Symbol = grid[offset_r][offset_c]
		if not offset_symbol.equals(symbol):
			return false
	return true

func score_dynamic_pattern(dr : int, dc : int, mult : int):
	var scoring_symbols = []
	var current_row = row
	var current_col = col
	var current_symbol = grid[current_row][current_col]
	while current_symbol.equals(symbol):
		scoring_symbols.append([current_row - row, current_col - col])
		current_row = current_row + dr
		current_col = current_col + dc
		if current_row > len(grid) or current_row < 0 or \
		   current_col > len(grid[row]) or current_col < 0:
			break
		current_symbol = grid[current_row][current_col]
	
	if len(scoring_symbols) > MIN_SYMBOLS:
		return symbol.value * len(scoring_symbols) * mult
	return 0

func score_horizontal() -> int:
	if not upgrade_data.unlocked_patterns[upgrade_data.PATTERNS.HORIZONTAL]:
		return 0
	return score_dynamic_pattern(0, 1, upgrade_data.PATTERNS.HORIZONTAL)

func score_vertical() -> int:
	if not upgrade_data.unlocked_patterns[upgrade_data.PATTERNS.VERTICAL]:
		return 0
	return score_dynamic_pattern(1, 0, upgrade_data.PATTERNS.VERTICAL)

func symbol_scored_for_pattern(pattern : int) -> bool:
	# need to move conditional guards to each pattern under diagonals (W, V, and regular)
	match pattern:
		upgrade_data.PATTERNS.DIAGONAL:
			return symbol.scored_diagonal
		upgrade_data.PATTERNS.VERTICAL:
			return symbol.scored_vert
		upgrade_data.PATTERNS.HORIZONTAL:
			return symbol.scored_horizon
	"""
	upgrade_data.PATTERNS.V:
		return symbol.scored_v
	upgrade_data.PATTERNS.W:
		return symbol.scored_w
	"""
	return false
