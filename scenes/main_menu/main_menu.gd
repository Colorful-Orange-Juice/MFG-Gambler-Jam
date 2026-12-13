extends Node

@onready var play_button = $MainMenuLayout/VBoxContainer/PlayButton/Play
@onready var credits_button = $MainMenuLayout/VBoxContainer/CreditsButton/Credits
@onready var title = $MainMenuLayout/VBoxContainer/Control/GameIcon

# hover animation settings
@export var hover_distance: float = 6.0
@export var hover_duration: float = 0.4
@export var reset_duration: float = 0.2
@export var animation_name: String = "main_menu_button"

func _ready():
	setup_button(play_button)
	setup_button(credits_button)

	play_button.pressed.connect(_on_play_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	
	# play title animation
	title.play()

# will play animations when hovering or not
func setup_button(button : Button):
	var anim = button.get_parent().find_child("AnimatedSprite2D*")
	var label = button.get_parent().find_child("Label*")

	var original_position = anim.position
	var original_label_position = label.position

	button.mouse_filter = Control.MOUSE_FILTER_STOP

	anim.stop()
	anim.frame = 0

	button.mouse_entered.connect(
		hover.bind(button, anim, label,
			original_position, original_label_position)
	)

	button.mouse_exited.connect(
		unhover.bind(button, anim, label,
			original_position, original_label_position)
	)

# hover animations
func hover(button, anim, label, original_position, original_label_position):
	anim.play(animation_name)

	var tween = create_tween().set_loops()
	button.set_meta("hover_tween", tween)

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_parallel(true)

	tween.tween_property(anim, "position:y",
		original_position.y - hover_distance, hover_duration)
	tween.tween_property(label, "position:y",
		original_label_position.y - hover_distance, hover_duration)

	tween.chain().tween_property(anim, "position:y",
		original_position.y, hover_duration)
	tween.parallel().tween_property(label, "position:y",
		original_label_position.y, hover_duration)

# stop hovering
func unhover(button, anim, label, original_position, original_label_position):
	anim.stop()
	anim.frame = 0

	if button.has_meta("hover_tween"):
		button.get_meta("hover_tween").kill()
		button.remove_meta("hover_tween")

	var tween = create_tween().set_parallel(true)

	tween.tween_property(anim, "position",
		original_position, reset_duration)
	tween.tween_property(label, "position",
		original_label_position, reset_duration)

# go to main scene
func _on_play_pressed():
	get_tree().change_scene_to_file(
		"res://scenes/overlord_node/main.tscn"
	)

# go to credit scene
func _on_credits_pressed():
	get_tree().change_scene_to_file("res://scenes/credits/credits.tscn")
