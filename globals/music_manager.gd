extends Node
@onready var main_loop : AudioStreamPlayer = $MainLoop

func _ready() -> void:
	if main_loop:
		main_loop.play()

func _on_near_end() -> void:
	if main_loop:
		main_loop.pitch_scale = 1.05

# Reset pitch scale state on new round
func _on_round_ended() -> void:
	if main_loop:
		main_loop.pitch_scale = 1.0
