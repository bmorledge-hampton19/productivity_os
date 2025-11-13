class_name OSButton extends WindowContent

@export var button_label: Label
@export var button_button: TextureButton
@export var progress_bar: ColorRect

@export var progress_fill_rate := 0.5
@export var income_modifier := 1.0
@export var xp_modifier := 20

var down: bool
var progress: float:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		var progress_bar_height = floor(progress_bar_max_height*progress)
		progress_bar.position.y = progress_bar_bottom_pos.y - progress_bar_height
		progress_bar.size.y = progress_bar_height

var progress_bar_bottom_pos: Vector2
var progress_bar_max_height: float

# Called when the node enters the scene tree for the first time.
func _ready():
	button_button.button_down.connect(button_pressed)
	button_button.button_up.connect(button_released)
	button_button.mouse_exited.connect(button_released)
	progress_bar_bottom_pos = progress_bar.position
	progress_bar_max_height = 224

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	generate_passive_xp(delta)
	progress = progress + progress_fill_rate*delta
	


func button_pressed():
	GameManager.os.focus_window(window)
	down = true
	region_rect.position.x += 256
	button_label.position.y += 16
	AudioManager.play_sound_effect(AudioManager.SoundEffect.BUTTON_DOWN)

func button_released():
	if down:
		region_rect.position.x -= 256
		button_label.position.y -= 16
		var output_ratio = progress**2
		earn_money(calculate_income(output_ratio), get_viewport().get_mouse_position())
		earn_xp(output_ratio)
		down = false
		progress = 0
		AudioManager.play_sound_effect(AudioManager.SoundEffect.BUTTON_UP)

func calculate_income(output_ratio: float):
	return output_ratio * income_modifier

func earn_xp(output_ratio: float):
	xp += output_ratio/xp_modifier
