extends Node

@export var next_scene : PackedScene

var days : int
var debt : int
@onready var label: RichTextLabel = $CanvasLayer/Label
@onready var continue_button: TextureButton = $CanvasLayer/ContinueButton

func _ready() -> void:
	continue_button.pressed.connect(_on_continue)
	var text = "Game Over!\n[b]You paid off %d in debt over %d days" % [debt, days]
	label.text = text

func _on_continue() -> void:
	get_tree().change_scene_to_packed(next_scene)
