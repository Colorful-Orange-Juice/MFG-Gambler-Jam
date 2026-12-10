extends Node2D

@export var upgrade_menu : PackedScene
@export var slot : PackedScene

var upgrade_menu_node : Node
var slot_node : Node
var clock : Node

func _ready() -> void:
	upgrade_menu_node = upgrade_menu.instantiate()
	slot_node = slot.instantiate()
	add_child(slot_node)
	clock = slot_node.get_node("GameTimer")
	if clock:
		clock.timeout.connect(switch_to_upgrade)

func switch_to_upgrade() -> void:
	clock.timeout.disconnect(switch_to_upgrade)
	remove_child(slot_node)
	add_child(upgrade_menu_node)

func switch_to_slot() -> void:
	remove_child(upgrade_menu_node)
	slot_node = slot.instantiate()
	add_child(slot_node)
	clock = slot_node.get_node("GameTimer")
	if clock:
		clock.timeout.connect(switch_to_upgrade)
