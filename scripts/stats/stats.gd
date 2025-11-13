class_name Stats extends WindowContent

@export var employee_number: Label
@export var rank_name: Label

@export var value_to_company: Label
@export var next_quota: Label
@export var deficit_header: Label
@export var deficit_amount_label: Label

@export var progress_bar: ColorRect
@export var seconds_remaining: Label
var progress_bar_max_width: float

# Called when the node enters the scene tree for the first time.
func _ready():
	progress_bar_max_width = progress_bar.size.x
	GameManager.on_money_change.connect(update_value)
	update_value(GameManager.money)

	# employee_number.text = "Employee " + "%010d" % randi()
	update_rank_info()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	progress_bar.size.x = progress_bar_max_width * (GameManager.quota_time_remaining/GameManager.QUOTA_TIME)
	progress_bar.color = lerp(Color.RED, Color.DARK_GREEN, progress_bar.size.x/progress_bar_max_width)
	if seconds_remaining:
		if window.data.tier == 2:
			seconds_remaining.text = "%.1fs" % GameManager.quota_time_remaining
		else:
			seconds_remaining.text = "%.4fs" % GameManager.quota_time_remaining


func on_upgrade(old_window: OSWindow):
	var old_stats := old_window.content as Stats
	employee_number.text = old_stats.employee_number.text
	GameManager.stats = self

func update_value(new_value):
	if new_value >= 0:
		value_to_company.text = "$%04.2f" % abs(new_value)
		value_to_company.modulate = Color.BLACK
	else:
		value_to_company.text = "-$%04.2f" % abs(new_value)
		value_to_company.modulate = MoneyAlert.NEGATIVE_COLOR
	
	if deficit_amount_label:
		var deficit_amount: float = GameManager.money - GameManager.current_quota
		if deficit_amount >= 0:
			deficit_header.text = "Surplus:"
			deficit_amount_label.text = "$%04.2f" % abs(new_value)
			deficit_amount_label.modulate = Color.BLACK
		else:
			deficit_header.text = "Deficit:"
			deficit_amount_label.text = "-$%04.2f" % abs(new_value)
			deficit_amount_label.modulate = MoneyAlert.NEGATIVE_COLOR

func update_rank_info():
	if GameManager.rank < 0: return
	rank_name.text = GameManager.current_rank_name
	next_quota.text = "$%04.2f" % GameManager.current_quota
	update_value(GameManager.money)


func handle_quota_cost():
	grab_focus()
	lose_money(GameManager.current_quota, global_position + Vector2(132, 112), true, AudioManager.SoundEffect.RANK_UP)
