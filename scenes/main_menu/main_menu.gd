extends Node

@onready var play_button = $Play
@onready var credits_button = $Credits

func _ready():
	setup_button(play_button)
	setup_button(credits_button)
	play_button.pressed.connect(_on_play_pressed)
	credits_button.pressed.connect(_on_credits_pressed)

func setup_button(button):
	var anim = button.get_node("AnimatedSprite2D")

	button.mouse_filter = Control.MOUSE_FILTER_STOP

	anim.stop()
	anim.frame = 0

	button.mouse_entered.connect(func():
		anim.play("main_menu_button")
	)

	button.mouse_exited.connect(func():
		anim.stop()
		anim.frame = 0
	)

func _on_play_pressed():
	get_tree().change_scene_to_file(
		"res://scenes/overlord_node/main.tscn"
	)

func _on_credits_pressed():
	pass
