extends Control

@onready var debt_lbl: Label = $MouseFilter/CanvasLayer/Debt

func _on_next_day_pressed() -> void:
	if get_parent().has_method("switch_to_slot"):
		get_parent().switch_to_slot()
	else:
		push_error("no switch_to_slot method")

func set_debt(debt : int):
	debt_lbl.text = "Debt: %d" % debt
