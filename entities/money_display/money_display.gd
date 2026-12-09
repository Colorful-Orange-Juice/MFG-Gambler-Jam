extends Control

@onready var label = $Label

func _ready() -> void:
	_on_money_updated(CurrencyManager.money)
	CurrencyManager.money_updated.connect(_on_money_updated)

func _on_money_updated(money : int) -> void:
	label.text = "%d" % money
