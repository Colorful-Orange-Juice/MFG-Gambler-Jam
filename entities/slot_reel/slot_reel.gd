class_name SlotReel extends Control

signal spin_finished
signal reroll_requested

const TILE_SIZE : float = 256
var VISIBLE_ROWS: int

@onready var layout_node : Control = $Layout
@onready var symbols_root : Control = $Layout/Symbols
@onready var left_line : NinePatchRect = $Layout/LeftReelLine
@onready var right_line : NinePatchRect = $Layout/RightReelLine

const SYMBOL_SCENE = preload("res://entities/symbol/symbol.tscn")
@export var upgrade_data : UpgradeData
# Moves symbols right without moving the dividers
@export var symbol_nudge_x : float = 20.0
# Screen pixels between the top of the reel window and the bottom of the reroll button.
@export var reroll_gap : float = 2.0
@export var reroll_scale : float = 1.5

## List of symbols in the scene (1 non-visible + 3 visible)
var _symbols: Array[Symbol] = []
var _target_idx: Array[int] = [] # [top_ip, mid_id, bottom_id]

## Total of number of steps to take
var _total_steps : int = 0
## Total number of steps that have been completed
var _steps_completed : int = 0
## Last pixel that was scrolled to by tween
var _last_scroll_px : float = 0.0

@onready var reroll_button : Button = $Layout/RerollButton

func _ready() -> void:
	# Dynamic creation of _symbols array to allow for expanding size
	# Required: For a N-row slot machine, N+1 tiles are needed
	for i in range(upgrade_data.rows + 1):
		var symbol : Symbol = SYMBOL_SCENE.instantiate()
		_symbols.append(symbol)
		symbols_root.add_child(symbol)
	
	VISIBLE_ROWS = _symbols.size() - 1
	symbols_root.size.y = upgrade_data.rows * TILE_SIZE
	
	_init_random_symbols()
	_init_symbol_positions()
	_init_scale_lines()
	#reroll_button.pressed.connect(_on_reroll_pressed)

## Shows or hides this reel's reroll button
func set_reroll_available(available : bool) -> void:
	reroll_button.visible = available

## Randomly initialize symbols
func _init_random_symbols() -> void:
	for symbol in _symbols:
		symbol.randomize()

## Sets symbols to inital positions
func _init_symbol_positions() -> void:
	for i in _symbols.size():
		_symbols[i].position.y = (i - 1) * TILE_SIZE
	
	#reroll_button.position.y = (_symbols.size() - 1) * TILE_SIZE + 50

func _init_scale_lines() -> void:
	left_line.size.y = upgrade_data.rows * TILE_SIZE
	right_line.size.y = upgrade_data.rows * TILE_SIZE

## Snaps tiles to the nearest tile boundary
func _snap_final_symbol_pos() -> void:
	for symbol in _symbols:
		symbol.position.y = roundf(symbol.position.y / TILE_SIZE) * TILE_SIZE

func spin_to(target_ids : Array[int], extra_cycles : int = 20, duration : float = 1.0) -> void:
	_target_idx = target_ids
	_total_steps = extra_cycles + VISIBLE_ROWS
	_steps_completed = 0
	_last_scroll_px = 0
	#_reset_symbol_positions()
	
	var total_distance : float = _total_steps * TILE_SIZE
	
	var tween : Tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(_on_scroll_step, 0.0, total_distance, duration)
	
	await tween.finished
	_snap_final_symbol_pos()
	# Emit spin_finished on exit
	spin_finished.emit()

func _on_scroll_step(curr_px: float) -> void:
	var delta : float = curr_px - _last_scroll_px
	_last_scroll_px = curr_px
	
	# Move every tile on reel
	for symbol in _symbols:
		symbol.position.y += delta
	
	# Check if the tile has crossed below the visible bottom (VISIBLE_ROWS * TILE_SIZE)
	for symbol in _symbols:
		# -1 to avoid floating point errors
		if (symbol.position.y > VISIBLE_ROWS * TILE_SIZE - 1):
			symbol.position.y -= _symbols.size() * TILE_SIZE
			_steps_completed += 1
			_set_next_symbol(symbol)

func _set_next_symbol(sym : Symbol) -> void:
	var remaining : int = _total_steps - _steps_completed
	
	# Check final VISIBLE_ROW wraps, injecting targetted symbols
	if (remaining >= 1 and remaining <= VISIBLE_ROWS):
		var symbol_id : int = _target_idx[remaining-1]
		sym.set_to(symbol_id)
		return
	
	# Every other wrap, pick a random symbol
	sym.randomize()

func _on_reroll_pressed() -> void:
	reroll_requested.emit()

func get_natural_size() -> Vector2:
	return Vector2(right_line.position.x + right_line.size.x, 
					upgrade_data.rows * TILE_SIZE)

# fits real inside the column of 'slot' screen pixels
func layout_column(slot : Vector2, s : float, left : bool, right : bool, half_gap : float) -> void:
	custom_minimum_size = slot
	_layout_contents(slot, s)
	
	# Edges of the column, converted into Layout's unscaled coordinates
	var column := Rect2(-layout_node.position / s, slot / s)
	
	_layout_dividers(column, left, right, half_gap)
	_layout_reroll_button(column.position.y, s)

# scales the reel and centers symbols in the column
func _layout_contents(slot : Vector2, s : float) -> void:
	var center_x : float = (right_line.position.x + right_line.size.x) / 2.0
	var symbols_center := Vector2(center_x - symbol_nudge_x, upgrade_data.rows * TILE_SIZE / 2.0)
	
	layout_node.scale = Vector2(s, s)
	layout_node.position = slot / 2.0 - symbols_center * s

# puts dividers on the column edges
func _layout_dividers(column : Rect2, left : bool, right : bool, half_gap : float) -> void:
	left_line.visible = left
	right_line.visible = right
	
	for line in [left_line, right_line]:
		line.position.y = column.position.y
		line.size.y = column.size.y
	
	left_line.position.x = column.position.x - half_gap - left_line.size.x / 2.0
	right_line.position.x = column.end.x + half_gap - right_line.size.x / 2.0
	
# Scales the button from its bottom center and places it above the window
func _layout_reroll_button(window_top : float, s : float) -> void:
	reroll_button.pivot_offset = Vector2(reroll_button.size.x / 2.0, reroll_button.size.y)
	reroll_button.scale = Vector2(reroll_scale, reroll_scale)
	reroll_button.position.y = window_top - reroll_button.size.y - reroll_gap / s
	
func set_dividers(left : bool, right : bool, half_gap : float) -> void:
	var width : float = get_natural_size().x  # read before moving right_line
	left_line.visible = left
	right_line.visible = right
	
	if left:
		left_line.position.x = -half_gap - left_line.size.x / 2.0
	if right:
		right_line.position.x = width + half_gap - right_line.size.x / 2.0

func get_symbols() -> Array[Symbol]:
	var res = _symbols.duplicate()
	res.sort_custom(func(a, b): return a.position.y < b.position.y)
	return res.slice(1, res.size())
