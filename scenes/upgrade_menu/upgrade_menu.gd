extends Control

@onready var debt_lbl: Label = $MouseFilter/CanvasLayer/Debt
@onready var buttons: Control = $Buttons
@onready var next_day: Button = $MouseFilter/CanvasLayer/NextDay
@onready var init_up: UpgradeButton = $Buttons/UpgradeButton

func _ready() -> void:
	await get_tree().process_frame
	for button in buttons.get_children():
		if button is UpgradeButton:
			button._draw_lines()

	if init_up.disabled == false and CurrencyManager.money <= 0:
		next_day.disabled = true
	
	init_up.bought.connect(_enable_next)

func _on_next_day_pressed() -> void:
	if get_parent().has_method("switch_to_slot"):
		get_parent().switch_to_slot()
	else:
		push_error("no switch_to_slot method")

func _enable_next()->void:
	next_day.disabled = false

func set_debt(debt : int):
	debt_lbl.text = "Debt: %d" % debt
