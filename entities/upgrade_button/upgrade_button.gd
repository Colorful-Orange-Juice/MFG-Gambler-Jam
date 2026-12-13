class_name UpgradeButton extends Button

const INITIAL_MULT = {
	UpgradeData.PATTERNS.V: 4,
	UpgradeData.PATTERNS.W: 5
}

# name, cost, desc
const F_DEFAULT : String = "[b][u]%s[/u]\n\nCosts: [color=green]$%d[/color][/b]\n\n%s"
const F_PURCHASED : String = "[b][u]%s[/u]\n\n[color=green]Purchased[/color][/b]\n\n%s"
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
@export var pattern : UpgradeData.PATTERNS = UpgradeData.PATTERNS.NONE
@export var autoslot : int

var x_center : float
var y_center : float
var reqs_met : bool = false
var already_bought : bool = false

var tooltip_desc : String = ''
var f_tt : String = F_DEFAULT

signal bought

func _ready() -> void:
	if not x_center and not y_center:
		call_deferred("_set_center")
	CurrencyManager.money_updated.connect(_update_background)
	reqs_met = _check_reqs()
	_update_background()
	_set_tooltip()

func _on_pressed() -> void:
	if CurrencyManager.money >= cost:
		bought.emit()
		already_bought = true
		_apply_upgrade()
		CurrencyManager.spend_money(cost)
		_reveal_next()
		_set_tooltip()

## Handle disabled clicks
func _gui_input(event: InputEvent) -> void:
	if disabled and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		SfxManager.play_error()

func _reveal_next() -> void:
	disabled = true
	add_theme_color_override("icon_disabled_color",Color.WHITE)
	for node in next_nodes:
		node.show()
		node.reqs_met = node._check_reqs()
		node.disabled = not node.reqs_met
		if not node.reqs_met:
			node.add_theme_color_override("icon_disabled_color",Color(0.49, 0.49, 0.49))
		node._update_background()
		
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
	if pattern:
		if INITIAL_MULT.has(pattern) and \
		   data.pattern_tiers[pattern] == 0:
			data.pattern_tiers[pattern] = INITIAL_MULT[pattern]
		else:
			data.pattern_tiers[pattern] = data.pattern_tiers[pattern] + 1
	if autoslot:
		data.autoslot = autoslot

func _draw_lines() -> void:
	for node in next_nodes:
		_draw_line_to(node)

func _draw_line_to(node : Node) -> void:
	var line : Line2D = Line2D.new()
	line.add_point(_get_icon_center())
	line.add_point((node.global_position-global_position)+node._get_icon_center())
	line.z_as_relative = false
	add_child(line)
	line.hide()
	line.default_color = Color.BLACK

func _get_icon_center() -> Vector2:
	return Vector2(x_center,y_center)

func _set_center() -> void:
	x_center = size.x/2
	y_center = icon.get_size().y/2

func _update_background(_money : int = 0) -> void:
	if (CurrencyManager.money >= cost and reqs_met) or already_bought:
		icon.region.position.y = 193 # blue
		return
	icon.region.position.y = 0	#red

func _check_reqs() -> bool:
	for req in requirements:
		if not req.already_bought:
			return false
	return true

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

func _set_tooltip() -> void:
	tooltip_desc = ""
	if already_bought:
		f_tt = F_PURCHASED
	if spin_speed:
		tooltip_desc += "Increases Reel Spin Speed\n"
	if col_inc:
		tooltip_desc += "Increases the Number of Rows and Columns by %d\n" % col_inc
		if not already_bought:
			tooltip_desc += "%d -> %d\n" % [data.columns, data.columns + col_inc]
	if payout_inc:
		tooltip_desc += "Increases Base Mutliplier by %0.2f\n" % payout_inc
		if not already_bought:
			tooltip_desc += "%0.2f -> %0.2f\n" % [data.payout_mul, data.payout_mul*payout_inc]
	if bet_unlock:
		tooltip_desc += tooltip_text + "\n"
	if pattern:
		tooltip_desc += tooltip_text + "\n"
	if autoslot:
		tooltip_desc += "Upgrades Your Auto Slot Payout to %d\n" % autoslot
		if not already_bought:
			tooltip_desc += "%d -> %d\n" % [data.autoslot, autoslot]
	if free_spin:
		if not already_bought:
			tooltip_desc += "\n[color=gold]Awards %d Free Spin[/color]\n" % free_spin

func _make_custom_tooltip(_for_text: String) -> Object:
	_set_tooltip()
	var tt = preload("res://entities/tooltip/tooltip.tscn").instantiate()
	const STYLEBOX = preload("res://assets/resources/ui/tooltip/tooltip_panel_stylebox.tres")
	var tt_str = f_tt % [text, tooltip_desc] if already_bought else f_tt % [text, cost, tooltip_desc]
	tt.get_node("RichTextLabel").text = tt_str
	theme.set_stylebox("panel","TooltipPanel",STYLEBOX)
	return tt
