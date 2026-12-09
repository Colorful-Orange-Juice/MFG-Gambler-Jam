class_name BetButton extends Control

@export var value : int = 1
@export var normal : Texture2D
@export var pressed : Texture2D

@onready var texture_button: TextureButton = $TextureButton

func _ready() -> void:
	texture_button.texture_normal = normal
	texture_button.texture_pressed = pressed
