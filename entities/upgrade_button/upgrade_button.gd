class_name UpgradeButton extends Button

@export var cost : int

@export_category("Upgrades")
@export var spin_speed : float
@export var col_inc : int
@export var row_inc : int
@export var payout_inc : float
@export var bet_unlock : bool
@export var free_spin : int
@export var reroll_col : int
@export var swap : bool
@export var pattern_idx : int

@export var next_nodes : Array[UpgradeButton]

func _ready() -> void:
	for node in next_nodes:
		_draw_line_to(node)

func _on_pressed() -> void:
	#if Money.money >cost:
	_apply_upgrade()
	_reveal_next()

func _reveal_next() -> void:
	disabled = true
	
	for node in next_nodes:
		node.show()
		node.disabled = false
	
	for child in get_children():
		child.show()

func _apply_upgrade() -> void:
	pass

func _draw_line_to(node : Node) -> void:
	var line : Line2D = Line2D.new()
	line.add_point(Vector2.ZERO + size/2)
	line.add_point((node.global_position-global_position)+node.size/2)
	line.z_as_relative = false
	add_child(line)
	line.hide()
