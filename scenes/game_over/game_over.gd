extends Node

const STATS = "Game Over!\n[b]You paid off %d in debt over %d days"

@export var data : UpgradeData
@export var next_scene : PackedScene
@onready var label: RichTextLabel = $CanvasLayer/Label
@onready var continue_button: TextureButton = $CanvasLayer/ContinueButton

func _ready() -> void:
	label.text = ""
	CurrencyManager.reset()
	continue_button.pressed.connect(_on_continue)
	data = UpgradeData.new()

func _on_continue() -> void:
	get_tree().change_scene_to_packed(next_scene)

func set_stats(debt, days) -> void:
	var text = STATS % [debt, days]
	label.text = text
