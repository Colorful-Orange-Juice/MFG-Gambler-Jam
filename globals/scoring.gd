extends Node

var grid : Array
var scored : Array

var test_grid = [
	[1, 2, 1],
	[3, 1, 2],
	[1, 2, 1]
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
	print(get_score(test_grid))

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
	for i in len(grid):
		scored.append([])
		for j in len(grid[i]):
			scored[i].append(false)

func shape_scored(r : int, c : int) -> bool:
	return scored[r][c]

func score_patterns(s, r : int, c: int) -> int:
	var shape_value : int = get_shape_value(s)
	for pattern in PATTERNS:
		var num_shapes : int = 1 + search_for_pattern(pattern, s, r, c)
		if num_shapes >= pattern["min"]:
			return shape_value * num_shapes * pattern["mult"]
	
	return 0

func get_shape_value(_s) -> int:
	return 1

func search_for_pattern(pattern, s, r, c) -> int:
	var dx = pattern["dx"]
	var dy = pattern["dy"]
	if (r + dx) >= len(grid):
		return 0
	if (c + dy) >= len(grid[r]):
		return 0
	var next_shape_in_pattern = grid[r + dx][c + dy]
	if next_shape_in_pattern != s:
		return 0
	else:
		return 1 + search_for_pattern(pattern, s, r + dx, c + dy)
