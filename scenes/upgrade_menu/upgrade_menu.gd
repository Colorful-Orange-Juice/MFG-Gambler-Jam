extends Control

func _on_next_day_pressed() -> void:
	get_tree().change_scene_to_file("res://entities/slot_machine/slot_machine.tscn")
