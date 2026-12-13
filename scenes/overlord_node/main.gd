extends Node2D

@export var upgrade_menu : PackedScene
@export var slot : PackedScene
@export var game_over : PackedScene
@export var debt : int = 1_000_000
@export_range(1.00, 1.1) var interest : float = 1.02

var upgrade_menu_node : Node
var slot_node : Node
var game_over_node : Node
var clock : Node
var lever : SlotLever

var days : int = 0

var init_upgrade_data : Dictionary

func _ready() -> void:
	upgrade_menu_node = upgrade_menu.instantiate()
	slot_node = slot.instantiate()
	game_over_node = game_over.instantiate()
	add_child(slot_node)
	init_upgrade_data = (slot_node as SlotMachine).upgrade_data.properties()
	clock = slot_node.find_child("GameTimer")
	lever = slot_node.find_child("SlotLever")
	if clock:
		clock.timeout.connect(switch_to_upgrade)

func switch_to_upgrade() -> void:
	clock.timeout.disconnect(switch_to_upgrade)
	while lever._is_spinning:
		await get_tree().process_frame
	await get_tree().process_frame
	remove_child(slot_node)
	if _day_complete():
		add_child(upgrade_menu_node)
		upgrade_menu_node.set_debt(debt)

func switch_to_slot() -> void:
	remove_child(upgrade_menu_node)
	slot_node = slot.instantiate()
	add_child(slot_node)
	clock = slot_node.find_child("GameTimer")
	lever = slot_node.find_child("SlotLever")
	if clock:
		clock.timeout.connect(switch_to_upgrade)

func _day_complete() -> bool:
	days += 1
	if CurrencyManager.money >= debt:
		_game_over()
		return false
	debt = int(debt * interest)
	return true

func _game_over() -> void:
	slot_node.upgrade_data.replace_upgrades(init_upgrade_data)
	add_child(game_over_node)
	game_over_node.set_stats(debt, days)
