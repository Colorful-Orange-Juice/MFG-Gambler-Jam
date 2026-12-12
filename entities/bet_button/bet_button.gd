class_name BetButton extends Control

@export var value : int = 1
@export var _normal : Texture2D
@export var _pressed : Texture2D

@onready var texture_button: TextureButton = $"."

func _ready() -> void:
	texture_button.texture_normal = _normal
	texture_button.texture_pressed = _pressed
