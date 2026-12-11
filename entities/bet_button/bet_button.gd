class_name BetButton extends TextureButton

@export var value : int = 1
@onready var amount: Label = $Amount

func disable() -> void:
	disabled = true
	amount.text = ""
	modulate = Color(Color.LIGHT_SLATE_GRAY)

func enable() -> void:
	disabled = false
	amount.text = "%d" % value
