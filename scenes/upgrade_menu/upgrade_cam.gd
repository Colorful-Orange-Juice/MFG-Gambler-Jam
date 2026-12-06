extends Camera2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	if event.is_action("zoom_in"):
		zoom.x = clampf(zoom.x+0.2, 1, 3)
		zoom.y = clampf(zoom.y+0.2, 1, 3)
	if event.is_action("zoom_out"):
		zoom.x = clampf(zoom.x-0.2, 1, 3)
		zoom.y = clampf(zoom.y-0.2, 1, 3)
