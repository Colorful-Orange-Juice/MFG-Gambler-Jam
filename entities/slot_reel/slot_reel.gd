class_name SlotReel extends Node2D

signal spin_finished

const TILE_SIZE : float = 128.0
var VISIBLE_ROWS: int

## Actual textures for each symbol
@export var symbol_textures : Array[Texture2D]

## List of texture rects in the scene (1 non-visible + 3 visible)
var _tiles: Array[TextureRect] = []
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
		if child is TextureRect:
			_tiles.append(child)
	
	VISIBLE_ROWS = _tiles.size() - 1
	_reset_tile_positions()
	
	# Initialize tiles with random textures
	for tile in _tiles:
		tile.texture = symbol_textures.pick_random()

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
	for tile in _tiles:
		tile.position.y += delta
	
	# Check if the tile has crossed below the visible bottom (VISIBLE_ROWS * TILE_SIZE)
	for tile in _tiles:
		# -1 to avoid floating point errors
		if (tile.position.y > VISIBLE_ROWS * TILE_SIZE - 1):
			tile.position.y -= _tiles.size() * TILE_SIZE
			_steps_completed += 1
			tile.texture = _get_next_texture()

func _get_next_texture() -> Texture2D:
	var remaining : int = _total_steps - _steps_completed
	
	# Check final 3 wraps, injecting targetted symbols
	if (remaining >= 1 and remaining <= VISIBLE_ROWS):
		var symbol_id : int = _target_symbols[remaining-1]
		return symbol_textures[symbol_id]
	
	# Every other wrap, pick a random symbol
	return symbol_textures.pick_random()

func _reset_tile_positions() -> void:
	for i in _tiles.size():
		_tiles[i].position.y = (i - 1) * TILE_SIZE

## Snaps tiles to the nearest tile boundary
func _reset_tile_positions_final() -> void:
	for tile in _tiles:
		tile.position.y = roundf(tile.position.y / TILE_SIZE) * TILE_SIZE
