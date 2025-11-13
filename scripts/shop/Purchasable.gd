class_name Purchasable extends Button

@export var sprite: TextureRect
@export var cost_label: Label
@export var sold_label: Label

var window_data: WindowData
var cost: float
var sold: bool

func init(p_window_data: WindowData):
	window_data = p_window_data
	sprite.texture = window_data.icon
	cost = window_data.cost*randf_range(0.8,1.25)
	cost_label.text = "$%04.2f" % cost

func sell():
	self_modulate.a = 0
	sold_label.show()
	sold = true
