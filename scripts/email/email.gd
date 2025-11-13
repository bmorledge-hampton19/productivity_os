class_name Email extends WindowContent

@export var inbox_control: Control
@export var inbox_scroll_container: ScrollContainer
@export var inbox: VBoxContainer
@export var email_preview_prefab: PackedScene

@export var message_viewer_control: Control
@export var back_button: Button
@export var message_view: Label
@export var message_scroll_container: ScrollContainer
@export var email_buttons_container: HBoxContainer
@export var email_button_prefab: PackedScene

var email_previews: Array[EmailPreview]
var email_buttons: Array[EmailButton]

# Called when the node enters the scene tree for the first time.
func _ready():
	inbox_control.show()
	message_viewer_control.hide()
	back_button.pressed.connect(return_to_inbox)
	add_focus_candidates([inbox_scroll_container, message_scroll_container, back_button])


func on_upgrade(old_window: OSWindow):
	var old_email := old_window.content as Email
	for preview in old_email.email_previews:
		add_message(preview.message)
		if preview.opened: email_previews[-1].open()
	GameManager.email = self


func add_message(message: EmailMessage, permanent := false):
	var new_message: EmailPreview = email_preview_prefab.instantiate()
	new_message.init(message, window.data.tier)
	new_message.pressed.connect(func(): open_email(new_message))
	if permanent:
		new_message.trash_button.hide()
	else:
		new_message.trash_button.pressed.connect(func(): delete_email(new_message))
	inbox.add_child(new_message)
	email_previews.append(new_message)
	add_focus_candidates([new_message, new_message.trash_button])

	AudioManager.play_sound_effect(AudioManager.SoundEffect.NEW_EMAIL)
	grab_focus()


func open_email(email_preview: EmailPreview):
	if not email_preview.opened:
		xp += 0.102 - 0.051*window.data.tier
		GameManager.quota_time_remaining += 1.0*(window.data.tier+1)
	var message := email_preview.open()

	message_view.text = message.contents
	if not message.option_selected:
		for option in message.options:
			var new_email_button: EmailButton = email_button_prefab.instantiate()
			new_email_button.text = option
			new_email_button.pressed.connect(message.options[option])
			new_email_button.pressed.connect(func(): select_option(message))
			email_buttons.append(new_email_button)
			email_buttons_container.add_child(new_email_button)
			add_focus_candidates([new_email_button])
	message_scroll_container.scroll_vertical = 0

	inbox_control.hide()
	message_viewer_control.show()

func delete_email(email_preview: EmailPreview):
	xp += 0.102 - 0.051*window.data.tier
	if window.data.tier == 2:
		earn_money(10, get_viewport().get_mouse_position())
	email_previews.erase(email_preview)
	email_preview.queue_free()
	AudioManager.play_sound_effect(AudioManager.SoundEffect.DELETE_EMAIL)

func select_option(message: EmailMessage):
	message.option_selected = true
	for email_button in email_buttons:
		email_button.queue_free()
	email_buttons.clear()

func return_to_inbox():
	inbox_control.show()
	message_viewer_control.hide()
	for email_button in email_buttons:
		email_button.queue_free()
	email_buttons.clear()
