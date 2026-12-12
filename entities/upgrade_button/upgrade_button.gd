class_name UpgradeButton extends Button

const INITIAL_MULT = {
	UpgradeData.PATTERNS.V: 4,
	UpgradeData.PATTERNS.W: 5
}

@export var data : Resource
@export var cost : int
@export var next_nodes : Array[UpgradeButton]
@export var requirements : Array[UpgradeButton]

@export_category("Upgrades")
@export var spin_speed : float
@export var col_inc : int
@export var row_inc : int
@export var payout_inc : float
@export var bet_unlock : bool
@export var free_spin : int
@export var reroll_col : int
@export var swap : bool
@export var pattern : UpgradeData.PATTERNS = UpgradeData.PATTERNS.HORIZONTAL
@export var autoslot : int

func _ready() -> void:
	for node in next_nodes:
		_draw_line_to(node)

func _on_pressed() -> void:
	if CurrencyManager.spend_money(cost):
		_apply_upgrade()
		_reveal_next()

func _reveal_next() -> void:
	disabled = true
	add_theme_color_override("icon_disabled_color",Color.WHITE)
	for node in next_nodes:
		node.show()
		var req_count : int = 0
		if node.requirements:
			for req in node.requirements:
				if req.disabled == true and req.visible:
					req_count+=1
		if req_count == len(node.requirements):
			node.disabled = false
		else:
			node.add_theme_color_override("icon_disabled_color",Color(0.49, 0.49, 0.49))
	
	for child in get_children():
		child.show()

func _apply_upgrade() -> void:
	if spin_speed:
		data.spin_speed -= spin_speed
	if col_inc:
		data.columns += col_inc
	if row_inc:
		data.rows += row_inc
	if payout_inc:
		data.payout_mul *= payout_inc
	if bet_unlock:
		_increase_max_bet()
	if free_spin:
		CurrencyManager.add_free_spins(free_spin)
	if reroll_col:
		data.reroll_level += reroll_col
	if swap:
		data.symbol_swap = true
	if pattern:
		if INITIAL_MULT.has(pattern) and \
		   data.pattern_tiers[pattern] == 0:
			data.pattern_tiers[pattern] = INITIAL_MULT[pattern]
		else:
			data.pattern_tiers[pattern] = data.pattern_tiers[pattern] + 1
	if autoslot:
		data.autoslot = autoslot

func _draw_line_to(node : Node) -> void:
	var line : Line2D = Line2D.new()
	line.add_point(Vector2.ZERO + size/2)
	line.add_point((node.global_position-global_position)+node.size/2)
	line.z_as_relative = false
	add_child(line)
	line.hide()
	line.default_color = Color.BLACK

func _increase_max_bet() -> void:
	match data.max_bet:
		1:
			data.max_bet = 2
		2:
			data.max_bet = 3
		3:
			data.max_bet = 5
		5:
			data.max_bet = 7
		7:
			data.max_bet = 11
		_: 
			push_warning("Max Bet Already 11")
