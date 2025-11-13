class_name WindowContent extends Sprite2D

var net_worth: float
var window: OSWindow
var xp: float:
	set(value):
		xp = clampf(value, 0.0, 1.0)
		window.resize_xp_bar(xp)
		if xp == 1.0 and not window.activePopup: on_max_xp.emit()

signal on_max_xp()

# Called when the node enters the scene tree for the first time.
func _ready():
	net_worth += window.data.cost


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass


func generate_passive_xp(delta: float, base_rate := 0.01):
	xp += base_rate*delta/(window.data.tier+1)

func earn_money(amount: float, pos: Vector2, big := false,
				sound_effect: AudioManager.SoundEffect =  AudioManager.SoundEffect.SMALL_INCOME):
	if big:
		GameManager.make_big_money_alert(window.z_index, pos, amount)
	else:
		GameManager.make_money_alert(window.z_index, pos, amount)
	net_worth += amount
	AudioManager.play_sound_effect(sound_effect)

func lose_money(amount: float, pos: Vector2, big := false,
				sound_effect: AudioManager.SoundEffect =  AudioManager.SoundEffect.SMALL_DEDUCTION):
	if big:
		GameManager.make_big_money_alert(window.z_index, pos, -amount)
	else:
		GameManager.make_money_alert(window.z_index, pos, -amount)
	net_worth -= amount/2
	AudioManager.play_sound_effect(sound_effect)

func add_focus_candidates(candidates: Array[Control]):
	for candidate in candidates:
		candidate.gui_input.connect(check_for_focus)

func check_for_focus(event: InputEvent):
	if event is InputEventMouseButton:
		var mouse_event = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			grab_focus()

func grab_focus():
	GameManager.focus_window(window)

@warning_ignore("unused_parameter")
func on_upgrade(old_window: OSWindow):
	pass
