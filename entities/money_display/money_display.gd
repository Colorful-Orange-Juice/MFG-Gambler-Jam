extends Control

@onready var label = $RichTextLabel

func _ready() -> void:
	_on_money_updated(CurrencyManager.money)
	CurrencyManager.money_updated.connect(_on_money_updated)

func _on_money_updated(money : int) -> void:
	label.text = "%d" % money

func prepend_winnings(score : int, mult : float, bet : int) -> void:
	var f_winnings = '[[color=orange]%d[/color] x [color=gold]%0.2f[/color] x [color=purple]%d[/color]]= [color=green]%d[/color] + %s' % [score, mult, bet, round(score * mult * bet), label.text]
	label.text = f_winnings
