class_name SlotMachine extends Node2D

@export var upgrade_data : UpgradeData
var symbol_data : SymbolData

@onready var scoring = $Scoring
@onready var reel_collection : HBoxContainer = $SlotMachineLayer/MachineLayout/SlotMachineBackground/ReelCollection
@export var max_reel_scale : float = 0.5
# Width of one column in unscaled units, lower = bigger symbols
@export var column_units : float = 370.0
const SLOT_REEL = preload("res://entities/slot_reel/slot_reel.tscn")

@onready var bets: HBoxContainer = $SlotMachineLayer/MachineLayout/SlotMachineForeground/BetButtonContainer
@onready var next_day = $SlotMachineLayer/NextDay
@onready var lever : SlotLever = $SlotMachineLayer/MachineLayout/LeverLayout/SlotLever
@onready var clock: GameTimer = $SlotMachineLayer/Indicators/GameTimer
@onready var money_display: Control = $SlotMachineLayer/Indicators/Displays/MoneyDisplay

@export var DEBUG_SLOTS : bool = false


## List of reels in the scene, built in ready
var reels : Array[SlotReel] = []
## Count of spin finished signals from reels
var signals_received : int = 0;

## Rerolls left for the day, refilled from UpgradeData when the scene loads
var _rerolls_left : int = 0

var _target_grid : Array[Array] = []

var BASE_SPIN_TIME : float
@export var COL_SPIN_MULT : float = 0.4

var current_bet : int = 0
var spin_bet : int = 0

var rng = RandomNumberGenerator.new()
var weights : Array[int]

func _ready() -> void:
	BASE_SPIN_TIME = upgrade_data.spin_speed
	_rerolls_left = upgrade_data.reroll_level
	DEBUG_SLOTS = (OS.is_debug_build() and DEBUG_SLOTS)
	
	if (DEBUG_SLOTS):
		CurrencyManager.add_money(100)
		print(CurrencyManager.money)
		print(upgrade_data.properties())
	
	lever.lever_flipped.connect(spin)
	
	# Dynamically find SlotReels so that slot machine can grow
	_init_reels()
	_set_bet_buttons()
	_get_autoslot_payout()
	_init_weights()
	
	# Set reroll properties after spawning reels
	#_init_reroll_buttons()
	signals_received = reels.size()
	
	# Music and sfx related signals for speed up near end and reseting 
	clock.near_end.connect(MusicManager._on_near_end)
	clock.tree_exiting.connect(MusicManager._on_round_ended)
	clock.near_end.connect(SfxManager.play_near_end)
	clock.tree_exiting.connect(SfxManager.play_round_end)
	clock.start()
	
	next_day.pressed.connect(func(): clock.timeout.emit())

func _input(event : InputEvent) -> void:
	if not event is InputEventKey or event.is_echo():
		return
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		_change_bet_button(-1)
	elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		_change_bet_button(1)

func _init_reels() -> void:
	# Create reels and add to scene
	for i in range(upgrade_data.columns):
		var reel : SlotReel = SLOT_REEL.instantiate()
		reel.upgrade_data = upgrade_data
		reel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		reel.spin_finished.connect(_handle_spin_finshed)
		reels.append(reel)
		reel_collection.add_child(reel)
	
	# Give every reel an equal slice of the window
	var count : int = reels.size()
	var sep : float = reel_collection.get_theme_constant("separation")
	var available : Vector2 = reel_collection.size
	var slot := Vector2((available.x - sep * (count - 1)) / count, available.y)
	var reel_scale : float = minf(slot.x / column_units, slot.y / (upgrade_data.rows * SlotReel.TILE_SIZE))
	
	for i in count:
		# Left half of the machine curves "(", right half curves ")"
		var show_left : bool = i > 0 and i <= count / 2.0
		var show_right : bool = i < count - 1 and i + 1 > count / 2.0
		reels[i].layout_column(slot, reel_scale, show_left, show_right, sep / 2.0 / reel_scale)
	
	for i in count:
		var show_left : bool = i > 0 and i <= count / 2.0
		var show_right : bool = i < count - 1 and i + 1 > count / 2.0
		reels[i].layout_column(slot, reel_scale, show_left, show_right, sep / 2.0 / reel_scale)

func _init_reroll_buttons() -> void:
	_set_rerolls_visible(_rerolls_left > 0)
	signals_received = reels.size()
	
	for col in reels.size():
		reels[col].reroll_requested.connect(reroll_column.bind(col))

func _init_weights() -> void:
	for symbol in symbol_data.SYMBOLS:
		weights.append(symbol.weight)
		
## Spins the slot machine
func spin() -> void:
	if signals_received < reels.size() or current_bet == 0 or not CurrencyManager.pay_for_spin(current_bet):
		lever.handle_spins_finished()
		return
	spin_bet = current_bet
	
	signals_received = 0
	_target_grid = _roll_outcome()
	
	# play related sfx
	SfxManager.play_lever_pull_2()
	SfxManager.play_spin_loop()

	if (DEBUG_SLOTS):
		print("Transposed Matrix:")
		print(_transpose_matrix(_target_grid))
	
	# Spin each reel
	for col in reels.size():
		var col_targets : Array[int] = []
		for row in reels[0].VISIBLE_ROWS:
			col_targets.append(_target_grid[col][row])
		reels[col].spin_to(col_targets, 10 + (col * 5), BASE_SPIN_TIME + (COL_SPIN_MULT))

func _set_bet_buttons() -> void:
	for child in bets.get_children():
		if child is BetButton:
			child.pressed.connect(_on_bet_button_pressed.bind(child))
			if upgrade_data.max_bet >= child.value:
				child.enable()
			else:
				child.disable()

func _change_bet_button(dir : int) -> void:
	var active_buttons : Array = []
	var new_button : BetButton
	for button in bets.find_children("BetButton*"):
		if not (button as BetButton).disabled:
			active_buttons.append(button)
	var active : int = -1
	for i in range(len(active_buttons)):
		if (active_buttons[i] as BetButton).button_pressed:
			active = i
	if active == -1 or (active + dir) < 0:
		new_button = active_buttons[0]
	elif (active + dir) > len(active_buttons) - 1:
		new_button = active_buttons[-1]
	else:
		new_button = active_buttons[active + dir]
	new_button.toggle_mode = true
	new_button.button_pressed = true
	new_button.pressed.emit()

func reroll_column(col : int) -> void:
	if _target_grid.is_empty() or signals_received < reels.size():
		return
	if _rerolls_left <= 0:
		return
	
	_rerolls_left -= 1
	if DEBUG_SLOTS:
		print("Rerolls left: %d" % _rerolls_left)
	_set_rerolls_visible(_rerolls_left > 0)
	
	var col_targets : Array[int] = []
	for row in reels[0].VISIBLE_ROWS:
		col_targets.append(randi_range(0, symbol_data.NUM_SYMBOLS-1))
	_target_grid[col] = col_targets
	
	signals_received = reels.size() - 1
	SfxManager.play_spin_loop()
	reels[col].spin_to(col_targets, 10, BASE_SPIN_TIME)

func _get_autoslot_payout() -> void:
	CurrencyManager.add_money(round(upgrade_data.payout_mul * upgrade_data.autoslot))

## Sets a targetted outcome
func _roll_outcome() -> Array[Array]:
	# Modify this method to create weighted outcomes
	var result : Array[Array] = []
	
	for col in reels.size():
		var col_ids : Array[int] = []
		for row in reels[0].VISIBLE_ROWS:
			col_ids.append(rng.rand_weighted(weights))
			pass
		result.append(col_ids)
	return result


## Wait until all reels have finished spinning before giving back button control
func _handle_spin_finshed() -> void:
	signals_received += 1
	
	if (signals_received < reels.size()):
		return
		

	SfxManager.stop_spin_loop()
	
	var symbol_outcome : Array[Array] = _get_symbol_outcome()
	
	if (DEBUG_SLOTS):
		print("Symbol Outcomes")
		print(symbol_outcome)
	
	var score : int = scoring.get_score(symbol_outcome)
	if score > 0:
		money_display.prepend_winnings(score, upgrade_data.payout_mul, spin_bet)
		var winnings : int = round(upgrade_data.payout_mul * spin_bet * score)
		SfxManager.play_payout(winnings, CurrencyManager.money)
		await _flash_winnings(symbol_outcome)
		CurrencyManager.add_money(winnings)
		if (DEBUG_SLOTS):
			print("Bet: %d, Score: %d, Winnings: %d" % [spin_bet, score, winnings])
	
	# Give functinality back to lever
	lever.handle_spins_finished()

	if CurrencyManager.money == 0 and CurrencyManager.free_spins == 0:
		await get_tree().create_timer(1.0).timeout
		clock.timeout.emit()

## Converts _target_grid into an array of symbols
func _get_symbol_outcome() -> Array[Array]:
	var symbols : Array[Array] = []
	
	for reel in reels:
		symbols.append(reel.get_symbols())

	return _transpose_matrix(symbols)

## Shows a reroll button under every reel, or hides them all
func _set_rerolls_visible(available : bool) -> void:
	for reel in reels:
		reel.set_reroll_available(available)

## Sets the current bet
func _on_bet_button_pressed(bet_button : BetButton) -> void:
	current_bet = bet_button.value
	if (DEBUG_SLOTS):
		print(current_bet)

## Transposes a given matrix
func _transpose_matrix(matrix: Array[Array]) -> Array[Array]:
	var transposed : Array[Array] = []
	var rows = matrix.size()
	var cols = matrix[0].size()
	
	for c in range(cols):
		transposed.append([])
		for r in range(rows):
			transposed[c].append(matrix[r][c])
	
	return transposed

func _exit_tree() -> void:
	## Stops the loop if the round ends while a reel is still spinning
	SfxManager.stop_spin_loop()

func _flash_winnings(symbols: Array[Array]) -> void:
	var tasks : Array[Callable] = []
	
	for r in symbols:
		for symbol in r:
			tasks.append(symbol.flash)
			
	await RunTasks.run_all(tasks)
