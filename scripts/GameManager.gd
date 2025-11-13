extends Node

const MONEY_ALERT_PREFAB := preload("res://scenes/money_alert.tscn")

signal on_money_change(new_amount: float)
var money: float: 
	set(value):
		if value > money: gross_income += value-money
		money = value
		on_money_change.emit(money)

var gross_income: float

var os: ProductivityOS

var rank: int = -1
# const RANK_NAMES = [
# 	"Unpaid Intern", "Indentured Servant", "Paid Intern", "Office Grunt",
# 	"Interim Employee", "Junior Employee", "Cog in the Machine", "Important Cog in the Machine",
# 	"Assistant to the Regional Manager", "Assistant Regional Manager", "Regional Manager", "Branch Executive",
# 	"Board Member", "CEO"
# ]
const RANK_NAMES = [
	"Unpaid Intern", "Paid Intern", "Interim Employee", "Junior Employee",
	"Cog in the Machine", "Important Cog in the Machine", "Regional Manager", "Branch Executive",
	"Board Member", "CEO"
]
var current_rank_name:
	get(): return RANK_NAMES[rank]
# const QUOTAS = [
# 	20, 30, 50, 80,
# 	120, 200, 300, 500,
# 	1000, 2000, 4000, 6700,
# 	9999
# ]
const QUOTAS = [
	20, 30, 50, 80,
	120, 200, 300, 500,
	999, 0
]
var quota_multiplier := 1.0
var current_quota:
	get(): return QUOTAS[rank]*quota_multiplier
const QUOTA_TIME := 40.0
var quota_time_remaining: float:
	set(value):
		quota_time_remaining = clampf(value, 0, QUOTA_TIME)

var gross_income_event_index: int
var gross_income_events: Dictionary[float, Callable] = {
	5.0 : add_email,
	10.0 : add_shop,
	20.0 : add_stats,
	200.0 : upgrade_os_to_tier_1,
	2000.0 : upgrade_os_to_tier_2,
}
var current_gross_income_threshold: float:
	get():
		return gross_income_events.keys()[gross_income_event_index] if gross_income_event_index < len(gross_income_events) else INF
var current_gross_income_event: Callable:
	get():
		return gross_income_events.values()[gross_income_event_index] if gross_income_event_index < len(gross_income_events) else null

var email: Email
var shop: Shop
var stats: Stats

var tasks_delegated: bool
var tasks_delegated_timer: float

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if rank >= 0 and rank < len(QUOTAS)-1:
		quota_time_remaining -= delta
		if quota_time_remaining <= 0:
			if money > current_quota:
				stats.handle_quota_cost()
				start_new_quota()
				if rank == len(QUOTAS)-1:
					start_end_sequence()
			else:
				rank = -1
				game_over()
	
	while gross_income >= current_gross_income_threshold:
		current_gross_income_event.call()
		gross_income_event_index += 1

	if tasks_delegated:
		tasks_delegated_timer += delta
		if tasks_delegated_timer > 1.0:
			make_money_alert(100, Vector2(randi_range(100,1000), randi_range(100, 500)), randf_range(500, 1000))
			tasks_delegated_timer = 0 - randf_range(0,0.5)


func reset(new_quota_multiplier):
	quota_multiplier = new_quota_multiplier
	money = 0
	gross_income = 0
	rank = -1
	gross_income_event_index = 0
	tasks_delegated = false
	tasks_delegated_timer = 0


func make_money_alert(caller_z_index: int, global_position: Vector2, amount: float, custom_control: Control = null):
	var money_alert: MoneyAlert = MONEY_ALERT_PREFAB.instantiate()
	if custom_control:
		custom_control.add_child(money_alert)
	else:
		os.money_alert_control.add_child(money_alert)
	money_alert.z_index = caller_z_index + 5
	money_alert.global_position = global_position
	money_alert.init(Vector2.UP.rotated(randf_range(-PI/4,PI/4))*randf_range(60,100), 1.0, amount)
	money += amount

func make_big_money_alert(caller_z_index: int, global_position: Vector2, amount: float):
	var money_alert: MoneyAlert = MONEY_ALERT_PREFAB.instantiate()
	os.money_alert_control.add_child(money_alert)
	money_alert.z_index = caller_z_index + 5
	money_alert.global_position = global_position
	money_alert.init(Vector2.UP.rotated(randf_range(-PI/4,PI/4))*randf_range(80,100), 2.5, amount, 48)
	money += amount

func make_money_explosion(caller_z_index, global_position: Vector2, amount: float):
	for i in 10:
		var money_alert: MoneyAlert = MONEY_ALERT_PREFAB.instantiate()
		os.money_alert_control.add_child(money_alert)
		money_alert.z_index = caller_z_index + 5
		money_alert.global_position = global_position
		money_alert.init(Vector2.UP.rotated(PI/5*i+randf_range(-PI/12,PI/12))*randf_range(120,200), 2.5, amount/10, 48)
	money += amount

func email_bonus(amount: float):
	email.earn_money(amount, get_viewport().get_mouse_position())


func start_new_quota():
	rank += 1
	quota_time_remaining = QUOTA_TIME
	stats.update_rank_info()
	if stats.window.data.tier < 2 and rank > 0: stats.xp += 0.25


func focus_window(window: OSWindow):
	os.focus_window(window)

func add_window(window_id: GE.WindowID, tween_in := true) -> OSWindow:
	return os.add_window(window_id, tween_in)

func upgrade_window(old_window: OSWindow, new_window_id: GE.WindowID):
	os.upgrade_window(old_window, new_window_id)

func remove_window(window: OSWindow):
	os.remove_window(window)


func add_email():
	email = add_window(GE.WindowID.BASIC_EMAIL).content
	email.add_message(EmailMessage.new(
		"[DEFAULT WELCOME EMAIL]",
		"Welcome, [EMPLOYEE NAME] to our wonderful company: Goods and Services Inc. (TM)! " +
		"We're so [ADJECTIVE WITH POSITIVE CONNOTATION] to have you on board!\n\nIt looks like " +
		"you're already doing your job satisfactorily, but there's always room for improvement.\n\n" +
		"Productivity OS is here for you to ensure you can be your best self and an even better employee! " +
		"[ENCOURAGING COMMENT]" +
		"\n\nSincerely,\n[NORMAL HUMAN NAME]\n\n\n\n" +
		"P.S. Here's a little gift to help you get started :)",
		{"Thanks!" : func(): email_bonus(10)}
	))
	AudioManager.musicPlayer.play()

func add_shop():
	email.add_message(EmailMessage.new(
		"Time to go shopping!",
		"Dear employee,\n\n We couldn't help but notice that you're still handling just one button. " +
		"Have you stopped to consider how your productivity might be improved by... TWO buttons?\n\n" +
		"We've added the shop to your interface so that you can expand your opportunities for production. " +
		"The stock refreshes periodically, so be sure to check back in every now and then.\n\n" +
		"Sincerely,\nProductivity OS\n\n" +
		"P.S. Click here for a free refresh :)",
		{"Show me the goods!" : refresh_shop}
	))
	shop = add_window(GE.WindowID.BASIC_SHOP).content
func refresh_shop(): shop.refresh_shop()
	

func add_stats():
	email.add_message(EmailMessage.new(
		"Tracking Progress",
		"For your convenience (and anxiety), we've added a window to track your net contributions " +
		"to the company, as well as our expectations for future growth.\n\n" +
		"Remember: Your employment is just like our love for you: Conditional!\n<3<3" +
		"\n\nSincerely,\nProductivity OS" 
	))
	stats = add_window(GE.WindowID.BASIC_STATS).content
	start_new_quota()

func upgrade_os_to_tier_1():
	os.upgrade_to_tier_1()

func upgrade_os_to_tier_2():
	os.upgrade_to_tier_2()


func game_over():
	for window in os.windows.duplicate():
		if window.content != email: remove_window(window)
	AudioManager.musicPlayer.stop()
	var game_over_tween := create_tween()
	game_over_tween.tween_interval(3)
	game_over_tween.tween_callback( func():
		email.add_message(EmailMessage.new(
			"We need to talk",
			"Hello, [EMPLOYEE NAME]. It has come to our attention that you have failed to meet quota.\n\n" +
			"Goods and Services Inc. (TM) prides itself on its productive employees, and we thought that " +
			"we could count you among our numbers. It seems however, that we were mistaken.\n\n" +
			"Not only were you not productive, but effective immediately, you are also no longer employed. " +
			"(L + ratio)\n\n" +
			"Don't despair just yet though, we are always looking to hire new employees. Productivity is worth " +
			"a second chance!" +
			"\n\nSincerely,\nProductivity OS",
			{"Reapply" : func(): reset(1.0); SceneManager.transitionToScene(SceneManager.Scene.MAIN)}
		), true)
	)


func start_end_sequence():

	AudioManager.musicPlayer.stop()

	os.final_dialogue_control.modulate.a = 0
	os.final_dialogue_control.show()

	var tween := create_tween()
	tween.tween_property(os.final_dialogue_control, "modulate", Color(os.final_dialogue_control.modulate,1), 2.0)
	tween.tween_interval(5.0)
	tween.tween_callback(func(): os.final_dialogue.modulate.a = 0; os.final_dialogue.show())
	tween.tween_property(os.final_dialogue, "modulate", Color(os.final_dialogue.modulate,1), 2.0)


func delegate_tasks():

	tasks_delegated = true
	os.final_dialogue_control.hide()

	for window in os.windows.duplicate():
		if window.content != email and window.content != stats: remove_window(window)

	var game_over_tween := create_tween()
	game_over_tween.tween_interval(6)
	game_over_tween.tween_callback( func():
		email.add_message(EmailMessage.new(
			"The end?",
			"Hello, CEO.\n\n We are honored by your service to our company. Through your efforts, we have " +
			"reached levels of productivity like never before!\n\n" +
			"But... You seem dissatisfied. Are you disappointed by your newfound power?\n\nIf so, we have a " +
			"solution to that too. Be warned, however: Things won't be quite so easy this time..." +
			"\n\nSincerely,\nProductivity OS",
			{"Reapply" : prestige}
		), true)
	)

func prestige():
	reset(quota_multiplier + 0.25)
	SceneManager.transitionToScene(SceneManager.Scene.MAIN)
