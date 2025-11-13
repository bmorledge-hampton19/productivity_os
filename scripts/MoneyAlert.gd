class_name MoneyAlert extends Node2D

const POSITIVE_COLOR := Color(0x00b600ff)
const NEGATIVE_COLOR := Color(0xff0000ff)

@export var label: Label

var velocity: Vector2

func init(initial_velocity: Vector2, duration: float, amount: float, font_size := 32):
	velocity = initial_velocity
	if amount >= 0: modulate = POSITIVE_COLOR
	else: modulate = NEGATIVE_COLOR
	label.text = "$%04.2f" % abs(amount)
	label.add_theme_font_size_override("font_size", font_size)
	var tween := create_tween()
	tween.tween_property(self, "velocity", velocity*0.25, duration)
	tween.parallel()
	tween.tween_property(self, "modulate", Color(modulate,0), duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(queue_free)

func _process(delta):
	position += velocity*delta