extends Node
var playback:AudioStreamPlaybackPolyphonic

## SfxManager (for global sfx) Scene References
@onready var near_end_sfx: AudioStreamPlayer = $NearEndSfx
@onready var round_end_sfx: AudioStreamPlayer = $RoundEndSfx
@onready var lever_grab_sfx: AudioStreamPlayer = $LeverGrabSfx
@onready var lever_pull_1_sfx: AudioStreamPlayer = $LeverPull1Sfx
@onready var lever_pull_2_sfx: AudioStreamPlayer = $LeverPull2Sfx
@onready var spin_loop_sfx: AudioStreamPlayer = $SpinLoopSfx
@onready var lever_full_sfx: AudioStreamPlayer = $LeverFullSfx
@onready var payout_sfx: AudioStreamPlayer = $PayoutSfx

## Volume constants
# ex: const IMPACT_VOLUME: float = -11.0

## Generic polyphony related constants
const MAX_VOICES: int = 8
const MAX_NEW_PER_STEP: int = 2
## Requests below this priority are dropped
const MIN_PRIORITY: float = 0.0

## Values are for playback play_stream params: stream, volume, scale
## Best used for UI Sfx
const SFX : Dictionary = {
	&"click": [preload("res://assets/audio/ui_sfx/confirm_03.ogg"), -7.5, 1.0],
	&"error": [preload("res://assets/audio/ui_sfx/error_02.ogg"), -8.0, 1.0],
	&"bet_1": [preload("res://assets/audio/sfx/bet1.ogg"), 0.0, 1.0],
	&"bet_2": [preload("res://assets/audio/sfx/bet2.ogg"), 0.0, 1.0],
	&"bet_3": [preload("res://assets/audio/sfx/bet3.ogg"), 0.0, 1.0],
	&"bet_5": [preload("res://assets/audio/sfx/bet4.ogg"), 0.0, 1.0],
	&"bet_7": [preload("res://assets/audio/sfx/bet5.ogg"), 0.0, 1.0],
	&"bet_11": [preload("res://assets/audio/sfx/bet6.ogg"), -1.0, 1.0],
}

## Specified default click incase we need other UI click sound groups
const DEFAULT_CLICK = &"click"
## Output bus name
const SFX_BUS = "Sfx"

## winnings/balance ratio for each extra payout sound
@export var payout_thresholds: Array[float] = [0.03, 0.09, 0.2, 0.4, 0.7]
## Seconds between each payout sound
@export var payout_offset: float = 0.05

## Generic polyphony stream for sfx, controls polyphony
# ex: var _impact_playback: AudioStreamPlaybackPolyphonic
## Queued poly_request() calls, shared by every poly stream
var _poly_requests: Array[Dictionary] = []


func _ready() -> void:
	## Register poly, one per playback sound
	# ex: _impact_playback = register_poly(MAX_VOICES)
	## Connect signals
	# ex: LevelManager.near_end.connect(_on_near_end)
	pass

## Create player with polyphonic stream and returns playback
func register_poly(max_voices: int = MAX_VOICES) -> AudioStreamPlaybackPolyphonic:
	var poly: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
	# number of audio player sounds that are accepted into stream
	poly.polyphony = max_voices
	
	var poly_player: AudioStreamPlayer = AudioStreamPlayer.new()
	poly_player.stream = poly
	poly_player.bus = SFX_BUS
	# add player to SfxManager scene
	add_child(poly_player)
	poly_player.play()
	return poly_player.get_stream_playback()

# ex: poly_request(_impact_playback, stream, speed, IMPACT_VOLUME, randf_range(0.8, 1.1))
## Queues a sound for a resgistered poly stream
## highest priority requests play first per physics process up to MAX_NEW_PER_STEP.
func poly_request(poly_playback: AudioStreamPlaybackPolyphonic, stream: AudioStream, priority: float, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if poly_playback == null or stream == null or priority < MIN_PRIORITY:
		return
	_poly_requests.append({"playback": poly_playback, "stream": stream, "priority": priority, "volume": volume_db, "pitch": pitch})

func _physics_process(_delta: float) -> void:
	if _poly_requests.is_empty():
		return

	# Highest priority first, dropped if too many new sounds this step
	_poly_requests.sort_custom(func(a, b): return a.priority > b.priority)
	for i in mini(MAX_NEW_PER_STEP, _poly_requests.size()):
		var r: Dictionary = _poly_requests[i]
		var poly_playback: AudioStreamPlaybackPolyphonic = r.playback
		# Returns INVALID_ID (doesn't play) when stream full
		poly_playback.play_stream(r.stream, 0.0, r.volume, r.pitch, AudioServer.PLAYBACK_TYPE_DEFAULT, SFX_BUS)
	_poly_requests.clear()

## Generic gameobject sfx function example (called by gameobject)
# unc play_explosion() -> void:
	#_explosion_playback.play_stream(EXPLOSION_SFX, 0.0, EXPLOSION_VOLUME, randf_range(0.9, 1.1), AudioServer.PLAYBACK_TYPE_DEFAULT, SFX_BUS)

## Lever sfx (called by SlotLever)
func play_lever_grab() -> void:
	lever_grab_sfx.play()

func play_lever_pull_1() -> void:
	lever_pull_1_sfx.play()

func play_lever_pull_2() -> void:
	lever_pull_2_sfx.play()

# Spacebar specific (grab + pull)
func play_lever_full() -> void:
	lever_full_sfx.play()

## Slot spin loop (called by SlotMachine)
func play_spin_loop() -> void:
	spin_loop_sfx.play()

func stop_spin_loop() -> void:
	spin_loop_sfx.stop()

func play_payout(winnings: int, balance: int) -> void:
	for i in payout_count(winnings, balance):
		payout_sfx.play()
		await get_tree().create_timer(payout_offset).timeout

# Returns number of payout sfx to play based on threshold
func payout_count(winnings: int, balance: int) -> int:
	var ratio: float = float(winnings) / maxi(balance, 1)
	var count: int = 1
	for threshold in payout_thresholds:
		if ratio >= threshold:
			count += 1
	return count

## Round sfx (called by SlotMachine timer)
func play_near_end() -> void:
	near_end_sfx.play()

func play_round_end() -> void:
	round_end_sfx.play()

## Poly example
# func impact_request(stream: AudioStream, speed: float) -> void:
	#poly_request(_impact_playback, stream, speed, IMPACT_VOLUME, randf_range(0.8, 1.1))

func _enter_tree() -> void:
	## UI stream (before any control nodes enter scene)
	playback = register_poly(32)
	get_tree().node_added.connect(_on_node_added)

## When UI control nodes added to scene tree, assign sfx and their related signals
func _on_node_added(node: Node) -> void:
	if node is not BaseButton:
		return
	var click: StringName = _get_click_sfx(node)
	# ex: hover
	# if not node.mouse_entered.is_connected(_play_hover):
	# 	node.mouse_entered.connect(_play_hover)
	var on_pressed: Callable = _play_clicked.bind(click)
	if node is UpgradeButton:
		on_pressed = _play_upgrade_clicked.bind(node)
	# Check if button has no connection to signal yet (new button instance)
	if not node.pressed.is_connected(on_pressed):
		node.pressed.connect(on_pressed)

## Disabled UI click function (called by UpgradeButton)
func play_error() -> void:
	_play_clicked(&"error")

## UpgradeButton bought state updates first
func _play_upgrade_clicked(button: UpgradeButton) -> void:
	_play_clicked(DEFAULT_CLICK if button.already_bought else &"error")

## Global UI play sfx function
func _play_clicked(sfx_name: StringName) -> void:
	var sfx: Array = SFX.get(sfx_name)
	if sfx:
		playback.play_stream(sfx[0], 0, sfx[1], sfx[2], AudioServer.PLAYBACK_TYPE_STREAM, SFX_BUS)

## Checks specific button groups and returns click sfx StringName to overwrite default
## StringName used for SFX dict lookup, else default
func _get_click_sfx(node: Node) -> StringName:
	# class name BetButton
	if node is BetButton:
		var bet_sfx: StringName = "bet_%d" % node.value
		if SFX.get(bet_sfx):
			return bet_sfx
	return DEFAULT_CLICK
