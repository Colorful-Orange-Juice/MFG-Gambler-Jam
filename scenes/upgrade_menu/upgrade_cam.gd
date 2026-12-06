extends Camera2D

var panning : bool = false
var over_button : bool = true

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if panning:
			position -= (event.relative).round()/zoom
	
	if event.is_action("cam_move"):
		if event.pressed:	# on press, allow if not on button
			panning = not over_button
		else :	# on release, dont allow panning 
			panning = false
	
	if event.is_action("zoom_in"):
		zoom.x = clampf(zoom.x+0.2, 1, 3)
		zoom.y = clampf(zoom.y+0.2, 1, 3)
	if event.is_action("zoom_out"):
		zoom.x = clampf(zoom.x-0.2, 1, 3)
		zoom.y = clampf(zoom.y-0.2, 1, 3)

# mouse filter is everything EXCEPT the buttons
func _on_mouse_filter_mouse_entered() -> void:
	over_button = false

func _on_mouse_filter_mouse_exited() -> void:
	over_button = true
