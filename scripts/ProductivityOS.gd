class_name ProductivityOS extends Node2D

@export var background1: ColorRect
@export var background2: ColorRect
@export var background3: ColorRect

@export var windows_control: Control
@export var money_alert_control: Control
@export var taskbar: Taskbar

@export var final_dialogue_control: Control
@export var final_dialogue_background: ColorRect
@export var final_dialogue: OSWindow

var windows: Array[OSWindow]
var focusedWindow: OSWindow

# Called when the node enters the scene tree for the first time.
func _ready():
	GameManager.os = self
	add_window(GE.WindowID.BASIC_BUTTON, false)
	# add_window(GE.WindowID.FAST_BUTTON)
	# add_window(GE.WindowID.PATIENT_BUTTON)
	# add_window(GE.WindowID.LIGHTNING_BUTTON)
	# add_window(GE.WindowID.DANGEROUS_BUTTON)
	# GameManager.add_email()
	# GameManager.add_shop()
	# GameManager.add_stats()


func upgrade_to_tier_1():
	taskbar.upgrade_to_tier_1()
	background2.show()
	var tween := create_tween()
	tween.tween_property(background2, "modulate", Color(background2.modulate, 1), 10)
	tween.tween_callback(func(): background1.hide())

func upgrade_to_tier_2():
	taskbar.upgrade_to_tier_2()
	background3.show()
	var tween := create_tween()
	tween.tween_property(background3, "modulate", Color(background3.modulate, 1), 10)
	tween.tween_callback(func(): background2.hide())


func focus_window(window: OSWindow):
	if window == focusedWindow: return
	for other_window in windows:
		if other_window.z_index > window.z_index: other_window.z_index -= 10
	window.z_index = (len(windows)-1) * 10
	windows_control.move_child(window, -1)
	focusedWindow = window


func add_window(window_id: GE.WindowID, tween_in := true) -> OSWindow:
	var window: OSWindow = WindowDB.packed_windows[window_id].instantiate()
	taskbar.add_item(window, tween_in)

	windows.append(window)
	windows_control.add_child(window)
	
	window.global_position = taskbar.global_position
	var target_position = Vector2(
		randf_range(0, get_viewport_rect().size.x-window.size.x),
		randf_range(0, get_viewport_rect().size.y-window.size.y-taskbar.region_rect.size.y),
	)
	if tween_in:
		window.scale = Vector2.ZERO
		var scale_tween := create_tween()
		scale_tween.tween_property(window, "global_position", target_position, 1.0).set_trans(Tween.TRANS_CUBIC)
		scale_tween.parallel()
		scale_tween.tween_property(window, "scale", Vector2.ONE, 1.0).set_trans(Tween.TRANS_CUBIC)
	else:
		window.global_position = target_position

	window.z_index = (len(windows)-1)*10
	taskbar.z_index += 10
	focusedWindow = window

	return window


func upgrade_window(old_window: OSWindow, new_window_id: GE.WindowID):
	var new_window: OSWindow = WindowDB.packed_windows[new_window_id].instantiate()

	taskbar.upgrade_item(old_window, new_window)

	windows.append(new_window)
	windows.erase(old_window)
	windows_control.add_child(new_window)
	new_window.position = old_window.position
	new_window.content.net_worth = old_window.content.net_worth
	new_window.content.on_upgrade(old_window)

	old_window.queue_free()
	focus_window(new_window)


func remove_window(window: OSWindow):
	windows.erase(window)
	taskbar.remove_item(window)
	if focusedWindow == window: focusedWindow = null
	window.queue_free()

	for remaining_window in windows:
		if remaining_window.z_index > window.z_index: remaining_window.z_index -= 10
	taskbar.z_index -= 10


