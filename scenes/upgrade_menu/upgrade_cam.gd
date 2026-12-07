extends Camera2D

const ZOOM_MIN : float = 0.2
const ZOOM_MAX : float = 1
const ZOOM_BUCKETS : int = 16
var ZOOM_SCALE : float

var panning : bool = false
var over_button : bool = true

var cam_center : Vector2

func _enter_tree() -> void:
	ZOOM_SCALE = (ZOOM_MAX-ZOOM_MIN) / ZOOM_BUCKETS
	zoom = Vector2.ONE * ZOOM_MAX
	cam_center = position

func _exit_tree() -> void:
	position = cam_center

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if panning:
			position =  get_screen_center_position() - (event.relative).round()/zoom
	
	if event.is_action("cam_move"):
		if event.pressed:	# on press, allow if not on button
			panning = not over_button
		else :	# on release, dont allow panning 
			panning = false
	
	if event.is_action("zoom_in"):
		zoom = Vector2.ONE * clampf(zoom.x+ZOOM_SCALE, ZOOM_MIN, ZOOM_MAX)
	if event.is_action("zoom_out"):
		zoom = Vector2.ONE * clampf(zoom.x-ZOOM_SCALE, ZOOM_MIN, ZOOM_MAX)

# mouse filter is everything EXCEPT the buttons
func _on_mouse_filter_mouse_entered() -> void:
	over_button = false

func _on_mouse_filter_mouse_exited() -> void:
	over_button = true
