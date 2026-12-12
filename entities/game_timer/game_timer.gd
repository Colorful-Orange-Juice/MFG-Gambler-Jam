class_name GameTimer extends Control

# Length of a level in seconds (Restriction 2)
@export var TIMER_LENGTH : int = 60
# Near end percentage (% of time remaining) for near end signal
@export var NEAR_END_PERCENT : float = 0.2

@onready var _timer : Timer = $Timer
@onready var _clock : TextureProgressBar = $CanvasLayer/Clock
@onready var clock_hand: Sprite2D = $CanvasLayer/ClockHand

## Fires once per round based on near end percentage
signal near_end
var _near_end_sent : bool = false

## Notifies a level complete
signal timeout

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_clock.max_value = TIMER_LENGTH as float
	_clock.value = 0
	
	_timer.wait_time = TIMER_LENGTH as float
	_timer.timeout.connect(_on_timeout)
	

func _process(delta: float) -> void:
	if (!_timer.is_stopped()):
		_update_ui(delta)
		_check_near_end()

## Start the level's timer
func start() -> void:
	_timer.start()

## Ends the level's timer
func end() -> void:
	_timer.end()

## Emits timeout on internal timeout firing
func _on_timeout() -> void:
	timeout.emit()

## Updates the clock ui element by delta seconds
func _update_ui(_delta: float) -> void:
	_clock.value = TIMER_LENGTH - _timer.time_left
	@warning_ignore("integer_division")
	clock_hand.rotation_degrees = _clock.value*(360/TIMER_LENGTH)

## Emits near end if valid (assuming we add skips eventually)
func _check_near_end() -> void:
	if not _near_end_sent and _timer.time_left <= TIMER_LENGTH * NEAR_END_PERCENT:
		_near_end_sent = true
		near_end.emit()
