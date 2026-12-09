class_name slot_machine extends Node2D

const Scoring = preload("res://entities/slot_machine/scoring.gd")
const SYMBOL = preload("res://entities/symbol/symbol.tscn")

@onready var scoring = Scoring.new()

@export var upgrade_data : Resource

@onready var canvas_layer : CanvasLayer = $ReelCollection
@onready var bets: CanvasLayer = $Bets
@onready var lever : SlotLever = $SlotLever

@export var DEBUG_SLOTS : bool = false

## List of reels in the scene, built in ready
var reels : Array[SlotReel] = []
## Count of spin finished signals from reels
var signals_received : int = 0;

var _target_grid : Array[Array] = []
var _symbol_outcome : Array[Array] = []
var _debug : bool = false

var BASE_SPIN_TIME : float
@export var COL_SPIN_MULT : float = 0.4

var current_bet : int = 0
var spin_bet : int = 0

func _ready() -> void:
	BASE_SPIN_TIME = upgrade_data.spin_speed
	_debug = (OS.is_debug_build() and DEBUG_SLOTS)
	
	if _debug:
		CurrencyManager.add_money(100)
		print(CurrencyManager.money)
	
	# Dynamically find SlotReels so that slot machine can grow
	for child in canvas_layer.get_children():
		if child is Node2D and child.name.contains("SlotReel") and child.visible:
			reels.append(child)
			(child as SlotReel).spin_finished.connect(_handle_spin_finshed)
	
	_reset_reel_position()
	
	lever.lever_flipped.connect(spin)
	
	for child in bets.get_children():
		if child is BetButton:
			var button : TextureButton = child.texture_button
			button.pressed.connect(_on_bet_button_pressed.bind(child))

## Wait until all reels have finished spinning before giving back button control
func _handle_spin_finshed() -> void:
	signals_received += 1
	
	if (signals_received >= reels.size()):
		lever.handle_spins_finished()
		var score : int = scoring.get_score(_symbol_outcome)
		if score > 0:
			var winnings : int = spin_bet * score
			CurrencyManager.add_money(winnings)
			if _debug:
				print("Bet: %d, Score: %d, Winnings: %d" % [spin_bet, score, winnings])
		_reset_symbol_outcome()

func _reset_symbol_outcome() -> void:
	for row in _symbol_outcome.size():
		for col in _symbol_outcome[row].size():
			_symbol_outcome[row][col].queue_free()
	_symbol_outcome = []

func _reset_reel_position() -> void:
	for i in reels.size():
		reels[i].position.x = (i) * reels[i].TILE_SIZE

func _on_bet_button_pressed(bet_button : BetButton) -> void:
	current_bet = bet_button.value
	if _debug:
		print(current_bet)

## Spins the slot machine
func spin() -> void:
	if current_bet == 0:
		lever.invalid_spin()
		return
	if not CurrencyManager.pay_for_spin(current_bet):
		lever.invalid_spin()
		return
	spin_bet = current_bet
	
	signals_received = 0
	_target_grid = _roll_outcome()
	_determine_symbol_outcome()
	
	if _debug:
		print(_transpose_matrix(_target_grid))
		print(_symbol_outcome)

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

func _determine_symbol_outcome() -> void:
	for r in _target_grid.size():
		_symbol_outcome.append([])
		for c in _target_grid[r].size():
			var symbol : Symbol = SYMBOL.instantiate()
			get_tree().current_scene.add_child(symbol)
			symbol.set_to(_target_grid[r][c])
			_symbol_outcome[r].append(symbol)
	_symbol_outcome = _transpose_matrix(_symbol_outcome)

func _transpose_matrix(matrix) -> Array[Array]:
	var transposed : Array[Array] = []
	for c in matrix.size():
		transposed.append([])
		for r in matrix[c].size():
			transposed[c].append(matrix[r][c])
	return transposed
