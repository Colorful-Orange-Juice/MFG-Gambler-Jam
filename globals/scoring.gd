extends Node

var grid : Array
var scored : Array

var test_grid = [
	[1, 2, 1],
	[3, 1, 2],
	[1, 2, 1]
]

var empty_grid = [
	[1, 2, 3],
	[4, 5, 6],
	[7, 8, 9]
]

var dont_double_score = [
	[1, 1, 1, 1],
	[0, 2, 3, 4],
	[5, 4, 3, 2]
]

var should_double_count = [
	[1, 2, 4],
	[1, 1, 1],
	[1, 5, 7]
]

var should_double_count_2 = [
	[1, 1, 1],
	[2, 1, 1],
	[1, 5, 7]
]

var jackpot = [
	[1, 1, 1],
	[1, 1, 1],
	[1, 1, 1]
]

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
	{ # right
		"dr": 1,
		"dc": 0,
		"mult": 2,
		"min": 3
	},
	{ # down
		"dr": 0,
		"dc": 1,
		"mult": 2,
		"min": 3
	}
]

func _ready() -> void:
	print("test ", get_score(test_grid))
	print("empty ", get_score(empty_grid))
	print("dont double ", get_score(dont_double_score))
	print("should double ", get_score(should_double_count))
	print("should double 2 ", get_score(should_double_count_2))
	print("JACKPOT! ", get_score(jackpot))

func get_score(g : Array) -> int:
	var score : int = 0
	grid = g
	reset_scored()
	for i in len(grid):
		for j in len(grid[i]):
			var shape = grid[i][j]
			if not shape_scored(i, j):
				score += score_patterns(shape, i, j)
	
	return score

func reset_scored() -> void:
	scored = []
	for r in len(grid):
		scored.append([])
		for c in len(grid[r]):
			scored[r].append(false)

func shape_scored(r : int, c : int) -> bool:
	return scored[r][c]

func score_patterns(s, r : int, c: int) -> int:
	var score : int = 0
	var shape_value : int = get_shape_value(s)
	for pattern in PATTERNS:
		var dr = pattern["dr"]
		var dc = pattern["dc"]
		var min_shapes = pattern["min"]
		var mult = pattern["mult"]
		# start with count of 1 to account for s
		var num_shapes : int = 1
		num_shapes += search_for_pattern(s, r, c, dr, dc)
		if num_shapes >= min_shapes:
			#set_scored(r, c, dr, dc)
			score += shape_value * num_shapes * mult
	
	return score

func get_shape_value(_s) -> int:
	return 1

func search_for_pattern(s, r, c, dr, dc) -> int:
	if (r + dr) >= len(grid):
		return 0
	if (c + dc) >= len(grid[r]):
		return 0
	var next_shape_in_pattern = grid[r + dr][c + dc]
	if next_shape_in_pattern != s:
		return 0
	else:
		return 1 + search_for_pattern(s, r + dr, c + dc, dr, dc)

func set_scored(r, c, dr, dc) -> void:
	scored[r][c] = true
	if (r + dr) >= len(scored):
		return
	if (c + dc) >= len(scored[r]):
		return
	set_scored(r + dr, c + dc, dr, dc)
