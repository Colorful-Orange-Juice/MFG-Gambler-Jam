class_name Credits extends Control

signal credits_ended

@export var speed : int = 100

@onready var credit_text = $CreditText
@onready var exit_label = $ExitLabel
@onready var dir : int = -1
@onready var credit_height = credit_text.size.y

func _ready() -> void:
	credits_ended.connect(_on_credits_ended)

func _process(delta):
	credit_text.position.y -= delta * speed
	if Input.is_key_pressed(KEY_ESCAPE) or Input.is_key_pressed(KEY_ENTER):
		credits_ended.emit()
	elif Input.is_anything_pressed():
		exit_label.show()
	
	if exit_label.visible:
		pulse(delta)
	
	if credit_text.position.y <= -1 * credit_height:
		credits_ended.emit()

func _on_credits_ended():
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")

func pulse(delta) -> void:
	exit_label.label_settings.outline_color.a += delta * dir
	exit_label.label_settings.font_color.a += delta * dir
	if exit_label.label_settings.font_color.a <= 0 or \
	   exit_label.label_settings.font_color.a >= 1:
		dir *= -1
