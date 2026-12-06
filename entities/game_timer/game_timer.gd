class_name GameTimer extends Control

# Length of a level in seconds (Restriction 2)
@export var TIMER_LENGTH : int = 60

@onready var _timer : Timer = $Timer
@onready var _clock : TextureProgressBar = $CanvasLayer/Clock

## Notifies a level complete
signal timeout

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_clock.max_value = TIMER_LENGTH as float
	_clock.value = TIMER_LENGTH as float
	
	_timer.wait_time = TIMER_LENGTH as float
	_timer.timeout.connect(_on_timeout)

func _process(delta: float) -> void:
	if (!_timer.is_stopped()):
		_update_ui(delta)

## Start the level's timer
func start() -> void:
	_timer.start()

## Ends the level's timer
func end() -> void:
	_timer.end();

## Emits timeout on internal timeout firing
func _on_timeout() -> void:
	timeout.emit()

## Updates the clock ui element by delta seconds
func _update_ui(delta: float) -> void:
	_clock.value -= delta
