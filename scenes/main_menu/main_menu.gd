extends Node

@onready var play_button = $Play
@onready var credits_button = $Credits

func _ready():
	setup_button(play_button)
	setup_button(credits_button)

	play_button.pressed.connect(_on_play_pressed)
	credits_button.pressed.connect(_on_credits_pressed)

# will play animations when hovering or not
func setup_button(button):
	var anim = button.get_node("AnimatedSprite2D")
	var label = button.get_node("Label")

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
	anim.play("main_menu_button")

	var tween = create_tween().set_loops()
	button.set_meta("hover_tween", tween)

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_parallel(true)

	tween.tween_property(anim, "position:y",
		original_position.y - 6, 0.4)
	tween.tween_property(label, "position:y",
		original_label_position.y - 6, 0.4)

	tween.chain().tween_property(anim, "position:y",
		original_position.y, 0.4)
	tween.parallel().tween_property(label, "position:y",
		original_label_position.y, 0.4)

# stop hovering
func unhover(button, anim, label, original_position, original_label_position):
	anim.stop()
	anim.frame = 0

	if button.has_meta("hover_tween"):
		button.get_meta("hover_tween").kill()
		button.remove_meta("hover_tween")

	var tween = create_tween().set_parallel(true)

	tween.tween_property(anim, "position",
		original_position, 0.2)
	tween.tween_property(label, "position",
		original_label_position, 0.2)

# go to main scene
func _on_play_pressed():
	get_tree().change_scene_to_file(
		"res://scenes/overlord_node/main.tscn"
	)

# go to credit scene
func _on_credits_pressed():
	pass
