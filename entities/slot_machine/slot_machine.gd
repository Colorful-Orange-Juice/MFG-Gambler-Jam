class_name slot_machine extends Node2D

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

## Spins the slot machine
func spin() -> void:
	_target_grid = _roll_outcome()
	
	if (OS.is_debug_build() and DEBUG_SLOTS):
		print(_target_grid)

	for col in reels.size():
		var col_targets : Array[int] = [
			_target_grid[col][0], # Top
			_target_grid[col][1], # Middle
			_target_grid[col][2], # Bottom
		]
		reels[col].spin_to(col_targets, 10 + (col * 5), BASE_SPIN_TIME + (col * COL_SPIN_MULT))

## Sets a targetted outcome
func _roll_outcome() -> Array[Array]:
	# Modify this method to create weighted outcomes
	var result : Array[Array] = []
	
	for col in reels.size():
		var col_ids : Array[int] = []
		for row in 3:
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
