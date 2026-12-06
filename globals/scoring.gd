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

const PATTERNS = [
	{ # br-diag
		"dx": 1,
		"dy": 1,
		"mult": 3,
		"min": 3
	},
	{ # bl-diag
		"dx": -1,
		"dy": 1,
		"mult": 3,
		"min": 3
	},
	{ # right
		"dx": 1,
		"dy": 0,
		"mult": 2,
		"min": 3
	},
	{ # down
		"dx": 0,
		"dy": 1,
		"mult": 2,
		"min": 3
	}
]

func _ready() -> void:
	print("test ", get_score(test_grid))
	print("empty ", get_score(empty_grid))
	print("dont double ", get_score(dont_double_score))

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
	for i in len(grid):
		scored.append([])
		for j in len(grid[i]):
			scored[i].append(false)

func shape_scored(r : int, c : int) -> bool:
	return scored[r][c]

func score_patterns(s, r : int, c: int) -> int:
	var shape_value : int = get_shape_value(s)
	for pattern in PATTERNS:
		var dx = pattern["dx"]
		var dy = pattern["dy"]
		var min_shapes = pattern["min"]
		var mult = pattern["mult"]
		# start with count of 1 to account for s
		var num_shapes : int = 1
		num_shapes += search_for_pattern(s, r, c, dx, dy)
		if num_shapes >= min_shapes:
			set_scored(r, c, dx, dy)
			return shape_value * num_shapes * mult
	
	return 0

func get_shape_value(_s) -> int:
	return 1

func search_for_pattern(s, r, c, dx, dy) -> int:
	if (r + dx) >= len(grid):
		return 0
	if (c + dy) >= len(grid[r]):
		return 0
	var next_shape_in_pattern = grid[r + dx][c + dy]
	if next_shape_in_pattern != s:
		return 0
	else:
		return 1 + search_for_pattern(s, r + dx, c + dy, dx, dy)

func set_scored(r, c, dx, dy) -> void:
	scored[r][c] = true
	if (r + dx) >= len(scored):
		return
	if (c + dy) >= len(scored[r]):
		return
	set_scored(r + dx, c + dy, dx, dy)
