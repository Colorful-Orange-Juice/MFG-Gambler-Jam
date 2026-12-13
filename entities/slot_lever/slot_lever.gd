class_name SlotLever extends Node2D

@onready var knob: Sprite2D = $Knob
@onready var base: Sprite2D = $Base
@export var return_speed : int = 500
@export_range(0.0, 1.0, 0.01) var flip_threshold : float = 0.9
## How far of pull for sfx
@export_range(0.0, 1.0, 0.01) var pull_sfx_start : float = 0.5

var y_min : float
var y_max : float
var is_held : bool = false

var _is_spinning : bool = false
var _is_pulling_down : bool = false

## Pull sound state this grab: 0 not played, 1 pull played
var _pull_stage : int = 0

signal lever_flipped

func _ready() -> void:
	y_min = knob.global_position.y
	y_max = knob.global_position.y + \
			base.texture.region.size.y + (0.5 * knob.texture.region.size.y)

func _process(delta: float) -> void:
	if _is_pulling_down:
		knob.global_position.y += delta * return_speed
		_on_lever_button_down()
	if not is_held and not _is_pulling_down and knob.global_position.y > y_min:
		knob.global_position.y -= delta * return_speed

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_SPACE:
		# Catch input before reaches UI elements
		get_viewport().set_input_as_handled()
	if _is_spinning:
		return
	if event is InputEventMouseButton:
		if not is_held and not _mouse_in_knob(event.global_position):
			return
		is_held = event.pressed
		if not is_held:
			_on_lever_button_down()
		else:
			_pull_stage = 0
			SfxManager.play_lever_grab()
	elif event is InputEventMouseMotion:
		if not is_held:
			return
		if event.global_position.y < y_min or event.global_position.y > y_max:
			return
		knob.global_position.y = event.global_position.y
		_update_pull_sfx()
	elif Input.is_key_pressed(KEY_SPACE):
		if not is_held and not (_is_pulling_down or _is_spinning):
			_is_pulling_down = true
			# Prevent space holds repeating sfx
			if knob.global_position.y <= y_min:
				SfxManager.play_lever_full()

func _mouse_in_knob(mouse_pos : Vector2) -> bool:
	var x_offset : float = knob.texture.region.size.x / 2
	var y_offset : float = knob.texture.region.size.y / 2
	
	var knob_x_min : float = knob.global_position.x - x_offset
	var knob_x_max : float = knob.global_position.x + x_offset
	var knob_y_min : float = knob.global_position.y - y_offset
	var knob_y_max : float = knob.global_position.y + y_offset
	
	return (mouse_pos.x > knob_x_min and mouse_pos.x < knob_x_max) and \
		   (mouse_pos.y > knob_y_min and mouse_pos.y < knob_y_max)

func _on_lever_button_down() -> void:
	if (_is_spinning):
		return
		
	var threshold : float = y_min + flip_threshold * (y_max - y_min)
	
	if knob.global_position.y > threshold:
		_is_spinning = true
		lever_flipped.emit()
		_is_pulling_down = false

func handle_spins_finished() -> void:
	_is_spinning = false

## Plays the pull sound once per grab as the knob starts moving
func _update_pull_sfx() -> void:
	var progress : float = (knob.global_position.y - y_min) / (y_max - y_min)
	if _pull_stage < 1 and progress >= pull_sfx_start:
		_pull_stage = 1
		SfxManager.play_lever_pull_1()
