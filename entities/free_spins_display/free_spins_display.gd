extends Control

const PREFIX : String = "Free Spins: "

@onready var label = $Label

func _ready() -> void:
	_on_spins_updated(CurrencyManager.free_spins)
	CurrencyManager.free_spins_updated.connect(_on_spins_updated)

func _on_spins_updated(spins : int) -> void:
	if spins <= 0:
		hide()
		return
	show()
	label.text = PREFIX + "%d" % spins
