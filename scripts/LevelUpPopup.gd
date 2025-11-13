class_name LevelUpPopup extends Sprite2D

@export var text: Label
@export var money_label: Label
@export var button: Button

var window_data: WindowData
var money_amount: float


func init(p_window_data: WindowData, p_money_amount: float):
	window_data = p_window_data
	money_amount = p_money_amount
	money_label.text = "$%04.2f" % abs(money_amount)

	if window_data == null:
		text.text = "SELL"
		money_label.modulate = MoneyAlert.POSITIVE_COLOR
	else:
		text.text = window_data.upgrade_descriptor
		money_label.modulate = MoneyAlert.NEGATIVE_COLOR
	
	if window_data == null:
		region_rect.position = Vector2(0, 128)
		material.set_shader_parameter("active", true)
	elif window_data.tier == 1:
		region_rect.position = Vector2.ZERO
	elif window_data.tier == 2:
		region_rect.position = Vector2(128, 0)
