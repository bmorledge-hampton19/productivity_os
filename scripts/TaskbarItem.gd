class_name TaskbarItem extends Node

@export var content_control: Control
@export var button: Button
@export var icon: TextureRect

var window: OSWindow

var scale_tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

func tween_in():
	var target_min_size := content_control.custom_minimum_size
	content_control.custom_minimum_size = Vector2.ZERO
	button.hide()
	scale_tween = create_tween()
	scale_tween.tween_property(content_control, "custom_minimum_size", target_min_size, 1.0).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_callback(initialize_button)

func initialize_button():
	button.show()
	button.button_down.connect(on_press)
	button.button_up.connect(on_release)
	button.mouse_exited.connect(on_release)
	button.pressed.connect(focus_window)

func on_press():
	if scale_tween: scale_tween.kill()
	scale_tween = create_tween()
	scale_tween.tween_property(icon, "scale", Vector2.ONE*0.8, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func on_release():
	if scale_tween: scale_tween.kill()
	scale_tween = create_tween()
	scale_tween.tween_property(icon, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func focus_window():
	GameManager.focus_window(window)
