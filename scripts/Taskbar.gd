class_name Taskbar extends Sprite2D

@export var background1: ColorRect
@export var background2: ColorRect
@export var background3: ColorRect

@export var taskbar_items_container: HBoxContainer
@export var taskbar_item_prefab: PackedScene

var taskbar_items: Dictionary[OSWindow, TaskbarItem]

func upgrade_to_tier_1():
	background2.show()
	var tween := create_tween()
	tween.tween_property(background2, "modulate", Color(background2.modulate, 1), 10)
	tween.tween_callback(func(): background1.hide())

func upgrade_to_tier_2():
	background3.show()
	var tween := create_tween()
	tween.tween_property(background3, "modulate", Color(background3.modulate, 1), 10)
	tween.tween_callback(func(): background2.hide())

func add_item(window: OSWindow, tween_in := true) -> TaskbarItem:
	var taskbar_item: TaskbarItem = taskbar_item_prefab.instantiate()
	taskbar_item.window = window
	taskbar_item.icon.texture = window.data.icon
	if tween_in: taskbar_item.tween_in()
	else: taskbar_item.initialize_button()
	taskbar_items[window] = taskbar_item
	taskbar_items_container.add_child(taskbar_item)
	return taskbar_item

func upgrade_item(old_window: OSWindow, new_window: OSWindow):
	taskbar_items[new_window] = taskbar_items[old_window]
	taskbar_items.erase(old_window)
	taskbar_items[new_window].icon.texture = new_window.data.icon
	taskbar_items[new_window].window = new_window

func remove_item(window: OSWindow):
	taskbar_items[window].queue_free()
	taskbar_items.erase(window)
