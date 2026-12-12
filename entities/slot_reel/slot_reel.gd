class_name SlotReel extends Control

signal spin_finished

const TILE_SIZE : float = 256
var VISIBLE_ROWS: int

@onready var layoutNode : Control = $Layout

## List of symbols in the scene (1 non-visible + 3 visible)
var _symbols: Array[Symbol] = []
var _target_idx: Array[int] = [] # [top_ip, mid_id, bottom_id]

## Total of number of steps to take
var _total_steps : int = 0
## Total number of steps that have been completed
var _steps_completed : int = 0
## Last pixel that was scrolled to by tween
var _last_scroll_px : float = 0.0

var x_offset : float

func _ready() -> void:
	# Dynamic creation of _symbols array to allow for expanding size
	# Required: For a N-row slot machine, N+1 tiles are needed
	for child in find_children("*"):
		if child is Symbol:
			_symbols.append(child)
	
	VISIBLE_ROWS = _symbols.size() - 1
	
	_init_symbol_positions()
	_init_random_symbols()
	_determine_x_offset()

## Randomly initialize symbols
func _init_random_symbols():
	for symbol in _symbols:
		symbol.randomize()

## Sets symbols to inital positions
func _init_symbol_positions() -> void:
	for i in _symbols.size():
		_symbols[i].position.y = (i - 1) * TILE_SIZE

## Determines the x-offset that comes from the left and right lines
func _determine_x_offset() -> void:
	for child in get_children():
		if child is TextureRect:
			x_offset += child.size.x
	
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
