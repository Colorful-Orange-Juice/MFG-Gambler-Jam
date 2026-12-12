class_name slot_machine extends Node2D

const Scoring = preload("res://scenes/slot_machine/scoring.gd")
var scoring = Scoring.new()

@export var upgrade_data : UpgradeData
var symbol_data : SymbolData

@onready var reel_collection : HBoxContainer = $CanvasLayer/ReelCollection
@onready var bets: HBoxContainer = $Bets/ButtonContainer
@onready var lever : SlotLever = $CanvasLayer/SlotLever

@export var DEBUG_SLOTS : bool = false

## List of reels in the scene, built in ready
var reels : Array[SlotReel] = []
## Count of spin finished signals from reels
var signals_received : int = 0;

var _target_grid : Array[Array] = []

var BASE_SPIN_TIME : float
@export var COL_SPIN_MULT : float = 0.4

var current_bet : int = 0
var spin_bet : int = 0

func _ready() -> void:
	BASE_SPIN_TIME = upgrade_data.spin_speed
	if upgrade_data.pattern_upgrade:
		scoring.shapes_unlocked = true
	DEBUG_SLOTS = (OS.is_debug_build() and DEBUG_SLOTS)
	
	if (DEBUG_SLOTS):
		CurrencyManager.add_money(100)
		print(CurrencyManager.money)
		scoring.shapes_unlocked = true
		print(upgrade_data.properties())
	
	# Dynamically find SlotReels so that slot machine can grow
	for child in find_children("*"):
		if child is SlotReel and child.visible:
			child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			reels.append(child)
			child.spin_finished.connect(_handle_spin_finshed)
	
	_scale_reel_size()
	
	lever.lever_flipped.connect(spin)
	
	for child in bets.get_children():
		if child is BetButton:
			var button : TextureButton = child.texture_button
			button.pressed.connect(_on_bet_button_pressed.bind(child))


## Spins the slot machine
func spin() -> void:
	if current_bet == 0 or not CurrencyManager.pay_for_spin(current_bet):
		lever.handle_spins_finished()
		return
	spin_bet = current_bet
	
	signals_received = 0
	_target_grid = _roll_outcome()
	
	if (DEBUG_SLOTS):
		print(_transpose_matrix(_target_grid))
	
	# Spin each reel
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
			col_ids.append(randi_range(0, symbol_data.NUM_SYMBOLS-1))
		result.append(col_ids)
	return result


## Wait until all reels have finished spinning before giving back button control
func _handle_spin_finshed() -> void:
	signals_received += 1
	
	if (signals_received >= reels.size()):
		lever.handle_spins_finished()
		
		var symbol_outcome : Array[Array] = _get_symbol_outcome()
		
		if (DEBUG_SLOTS):
			print(symbol_outcome)
		
		var score : int = scoring.get_score(symbol_outcome)
		if score > 0:
			var winnings : int = spin_bet * score
			CurrencyManager.add_money(winnings)
			if (DEBUG_SLOTS):
				print("Bet: %d, Score: %d, Winnings: %d" % [spin_bet, score, winnings])

## Converts _target_grid into an array of symbols
func _get_symbol_outcome() -> Array[Array]:
	var symbols : Array[Array] = []
	
	for col in _target_grid.size():
		symbols.append([])
		for row in _target_grid[0].size():
			var sym : Symbol = Symbol.new()
			sym.set_to(_target_grid[col][row], false)
			symbols[col].append(sym)
	
	return _transpose_matrix(symbols)

## Scale reel size to fit in HBoxContainer
func _scale_reel_size() -> void:
	var x_factor = min(1.0, 3.0 / reels.size())
	var y_factor = min(1.0, 3.0 / 3.0)
	
	for reel in reels:
		reel.layoutNode.scale = Vector2(x_factor, y_factor)

## Sets the current bet
func _on_bet_button_pressed(bet_button : BetButton) -> void:
	current_bet = bet_button.value
	if (DEBUG_SLOTS):
		print(current_bet)

## Transposes a given matrix
func _transpose_matrix(matrix) -> Array[Array]:
	var transposed : Array[Array] = []
	for c in matrix.size():
		transposed.append([])
		for r in matrix[c].size():
			transposed[c].append(matrix[r][c])
	
	return transposed
