class_name FinalButton extends OSButton



# Called when the node enters the scene tree for the first time.
func _ready():
	button_button.button_down.connect(button_pressed)
	button_button.button_up.connect(button_released)
	button_button.mouse_exited.connect(button_released)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
	


func button_pressed():
	down = true
	region_rect.position.x += 256
	button_label.position.y += 16
	AudioManager.play_sound_effect(AudioManager.SoundEffect.BUTTON_DOWN)

func button_released():
	if down:
		region_rect.position.x -= 256
		button_label.position.y -= 16
		down = false
		AudioManager.play_sound_effect(AudioManager.SoundEffect.BUTTON_UP)
		GameManager.delegate_tasks()
