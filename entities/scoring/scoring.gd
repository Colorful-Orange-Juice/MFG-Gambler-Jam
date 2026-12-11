extends Node

const W_PATTERN : Array[Array] = [[0,0], [1, 1], [0, 2], [1, 3], [0, 4]]
const V_PATTERN : Array[Array] = [[0,0], [1, 1], [2, 2], [1, 3], [0, 4]]
const MIN_SYMBOLS : int = 3

@export var upgrade_data : UpgradeData

const W : int = upgrade_data.PATTERNS.W
const V : int = upgrade_data.PATTERNS.V
const HORIZONTAL : int = upgrade_data.PATTERNS.HORIZONTAL
const VERTICAL : int = upgrade_data.PATTERNS.VERTICAL
const DIAGONAL : int = upgrade_data.PATTERNS.DIAGONAL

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

func score_patterns() -> int:
	var score : int = 0
	score += score_diagonal()
	if not symbol_scored_for_pattern(HORIZONTAL):
		score += score_horizontal()
	if not symbol_scored_for_pattern(VERTICAL):
		score += score_vertical()
	
	return score

func score_diagonal() -> int:
	var score : int = 0
	if upgrade_data.unlocked_patterns[W] and \
	   not symbol_scored_for_pattern(W):
		score += score_static_pattern(W_PATTERN, W)
	if upgrade_data.unlocked_patterns[V] and \
	   not symbol_scored_for_pattern(V):
		score += score_static_pattern(V_PATTERN, V)
	if upgrade_data.unlocked_patterns[DIAGONAL] and \
	   not symbol_scored_for_pattern(DIAGONAL):
		score += score_dynamic_pattern(1, 1, DIAGONAL)
		score += score_dynamic_pattern(1, -1, DIAGONAL)
	return score

func symbol_scored_for_pattern(pattern : int) -> bool:
	# need to move conditional guards to each pattern under diagonals (W, V, and regular)
	match pattern:
		DIAGONAL:
			return symbol.scored_diagonal
		VERTICAL:
			return symbol.scored_vert
		HORIZONTAL:
			return symbol.scored_horizon
		V:
			return symbol.scored_v
		W:
			return symbol.scored_w
	return false

func score_static_pattern(pattern : Array[Array], pattern_type : int) -> int:
	var mult : int = upgrade_data.pattern_multipliers[pattern_type]
	var score : int = 0
	var inverted : Array = []
	for p in pattern:
		inverted.append([p[0] * -1, p[1]])
	var num_symbols = len(pattern)
	
	if pattern_found(pattern):
		score += symbol.value * num_symbols * mult
		set_pattern_scored(pattern, pattern_type)
	if pattern_found(inverted):
		score += symbol.value * num_symbols * mult
		set_pattern_scored(inverted, pattern_type)
	
	return score

func pattern_found(pattern : Array[Array]) -> bool:
	for offset in pattern:
		var offset_r : int = row + offset[0]
		var offset_c : int = col + offset[1]
		if offset_r > len(grid) or offset_r < 0 or \
		   offset_c > len(grid[row]) or offset_c < 0:
			return false
		var offset_symbol : Symbol = grid[offset_r][offset_c]
		if not offset_symbol.equals(symbol):
			return false
	return true

func set_pattern_scored(symbols : Array, pattern : int) -> void:
	for s in symbols:
		var target_symbol : Symbol = grid[row + s[0]][col + s[1]]
		target_symbol.scored(pattern)

func score_dynamic_pattern(dr : int, dc : int, pattern_type : int) -> int:
	var mult : int = upgrade_data.pattern_multipliers[pattern_type]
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
		set_pattern_scored(scoring_symbols, pattern_type)
		return symbol.value * len(scoring_symbols) * mult
	return 0

func score_horizontal() -> int:
	if not upgrade_data.unlocked_patterns[HORIZONTAL]:
		return 0
	return score_dynamic_pattern(0, 1, upgrade_data.pattern_multipliers[HORIZONTAL])

func score_vertical() -> int:
	if not upgrade_data.unlocked_patterns[VERTICAL]:
		return 0
	return score_dynamic_pattern(1, 0, upgrade_data.pattern_multipliers[VERTICAL])
