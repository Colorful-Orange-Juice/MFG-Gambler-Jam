class_name SlotLever extends Control

@onready var lever : TextureButton = $Lever

const DELAY : float = 0.5
var _is_spinning : bool = false

signal lever_flipped

func _on_lever_button_down() -> void:
	if (_is_spinning):
		return
	_is_spinning = true
	lever_flipped.emit()

func handle_spins_finished() -> void:
	await get_tree().create_timer(DELAY).timeout
	_is_spinning = false

func invalid_spin() -> void:
	_is_spinning = false
