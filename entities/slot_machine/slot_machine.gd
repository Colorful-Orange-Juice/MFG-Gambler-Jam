class_name slot_machine extends Node2D

const Scoring = preload("uid://byn32an26737v")
@onready var scoring = Scoring.new()

@onready var canvas_layer : CanvasLayer = $ReelCollection
@onready var button : Button = $Button

@export var DEBUG_SLOTS : bool = false

## List of reels in the scene, built in ready
var reels : Array[SlotReel] = []
## Count of spin finished signals from reels
var signals_received : int = 0;

var _target_grid : Array[Array] = []

@export var BASE_SPIN_TIME : float = 1.2
@export var COL_SPIN_MULT : float = 0.4


func _ready() -> void:
	# Dynamically find SlotReels so that slot machine can grow
	for child in canvas_layer.get_children():
		if child is Node2D and child.name.contains("SlotReel") and child.visible:
			reels.append(child)
			(child as SlotReel).spin_finished.connect(_handle_spin_finshed)
			
	_reset_reel_position()

## Spins the slot machine
func spin() -> void:
	_target_grid = _roll_outcome()
	
	if (OS.is_debug_build() and DEBUG_SLOTS):
		print(_transpose_target())

	for col in reels.size():
		var col_targets : Array[int] = []
		for row in reels[0].VISIBLE_ROWS:
			col_targets.append(_target_grid[col][row])
			
		reels[col].spin_to(col_targets, 10 + (col * 5), BASE_SPIN_TIME + (col * COL_SPIN_MULT))

## Sets a targetted outcome
func _roll_outcome() -> Array[Array]:
	# Modify this method to create weighted outcomes
	var result : Array[Array] = []
	
	for col in reels.size():
		var col_ids : Array[int] = []
		for row in reels[0].VISIBLE_ROWS:
			col_ids.append(randi_range(0, 6))
		result.append(col_ids)
	return result

## Spin wheel and disable the button from being pressed
func _on_button_pressed() -> void:
	signals_received = 0
	
	# Repeated button presses mess up the tween, disable the button
	button.disabled = true
	spin()

## Wait until all reels have finished spinning before giving back button control
func _handle_spin_finshed() -> void:
	signals_received += 1
	
	if (signals_received >= reels.size()):
		button.disabled = false
		var res := _to_type(_transpose_target())
		print(res)
		print(scoring.get_score(res))

func _reset_reel_position() -> void:
	for i in reels.size():
		reels[i].position.x = (i) * reels[i].TILE_SIZE
		
func _transpose_target() -> Array[Array]:
	var rows : int = _target_grid.size()
	var cols : int = _target_grid[0].size()
	var res : Array[Array] = []
	
	for c in range(cols):
		var new_row := []
		new_row.resize(rows)
		for r in range(rows):
			new_row[r] = _target_grid[r][c]
		res.append(new_row)
		
	return res

func _to_type(matrix: Array[Array]) -> Array[Array]:
	var res : Array[Array] = matrix.duplicate(true)
	for x in range(matrix.size()):
		for y in range(matrix[0].size()):
			res[x][y] = reels[0]._symbols[0].SYMBOLS[matrix[x][y]].type
	return res
