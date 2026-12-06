class_name SlotReel extends Node2D

signal spin_finished

const TILE_SIZE : float = 256
var VISIBLE_ROWS: int

## Actual textures for each symbol
@export var symbols : Array[Symbol]

## List of symbols in the scene (1 non-visible + 3 visible)
var _symbols: Array[Symbol] = []
var _target_symbols: Array[int] = [] # [top_ip, mid_id, bottom_id]

## Total of number of steps to take
var _total_steps : int = 0
## Total number of steps that have been completed
var _steps_completed : int = 0
## Last pixel that was scrolled to by tween
var _last_scroll_px : float = 0.0

func _ready() -> void:
	# Dynamic creation of _tiles array to allow for expanding size
	# Required: One tile must remain off screen
	for child in get_children():
		if child is Symbol:
			_symbols.append(child)
	
	VISIBLE_ROWS = _symbols.size() - 1
	_reset_tile_positions()
	
	# Initialize tiles with random textures
	for symbol in _symbols:
		symbol.randomize()

func spin_to(target_ids : Array[int], extra_cycles : int = 20, duration : float = 1.0) -> void:
	_target_symbols = target_ids
	_total_steps = extra_cycles + VISIBLE_ROWS
	_steps_completed = 0
	_last_scroll_px = 0
	_reset_tile_positions()
	
	var total_distance : float = _total_steps * TILE_SIZE
	
	var tween : Tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(_on_scroll_step, 0.0, total_distance, duration)
	
	await tween.finished
	_reset_tile_positions_final()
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
	
	# Check final 3 wraps, injecting targetted symbols
	if (remaining >= 1 and remaining <= VISIBLE_ROWS):
		var symbol_id : int = _target_symbols[remaining-1]
		sym.set_to(symbol_id)
	
	# Every other wrap, pick a random symbol
	sym.randomize()

func _reset_tile_positions() -> void:
	for i in _symbols.size():
		_symbols[i].position.y = (i - 1) * TILE_SIZE

## Snaps tiles to the nearest tile boundary
func _reset_tile_positions_final() -> void:
	for symbol in _symbols:
		symbol.position.y = roundf(symbol.position.y / TILE_SIZE) * TILE_SIZE

func symbols_to_array() -> Array[Symbol]:
	return _symbols.slice(0, _symbols.size() - 1)
