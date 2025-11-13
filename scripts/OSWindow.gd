@tool
class_name OSWindow extends NinePatchRect

@export var focus_region: Button
@export var header: Button
@export var xp_bar: ColorRect
@export var content: WindowContent:
	set(value):
		content = value
		if content:
			var content_size := content.region_rect.size*content.scale
			content.position = content_size/2 + Vector2(12,24)
			if not Engine.is_editor_hint(): content.window = self
			size = content_size + Vector2(24,36)
			pivot_offset.x = size.x/2
			focus_region.size = size
			if filling:
				filling.size.x = size.x-24
				filling.size.y = size.y-36
			header.size.x = size.x + 4
			header.size.y = 32
			xp_bar_max_width = size.x-32
			if xp_bar_outline:
				xp_bar_outline.size.x = size.x-24

@export var filling: ColorRect
@export var xp_bar_outline: NinePatchRect	

@export var upgrade_prefab: PackedScene

@export var id: GE.WindowID = GE.WindowID.NONE
var data: WindowData:
	get: return WindowDB.window_data[id] if id != 0 else null

var header_grabbed: bool
var mouse_grab_offset: Vector2

var xp_bar_max_width: float
var upgradeIndex: int

var activePopup: LevelUpPopup

# Called when the node enters the scene tree for the first time.
func _ready():
	if header:
		header.button_down.connect(grab_window)
		header.button_up.connect(release_window)
	if focus_region:
		focus_region.button_down.connect(func(): GameManager.os.focus_window(self))
	upgradeIndex = randi_range(0,1)
	if content:
		content.on_max_xp.connect(level_up)
		if data.tier == 2 and data.permanent: xp_bar.hide(); xp_bar_outline.hide()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	
	if header_grabbed:
		var viewport_size := get_viewport_rect().size
		global_position = get_viewport().get_mouse_position() - mouse_grab_offset
		global_position.x = clampf(global_position.x, 12.0 - size.x, viewport_size.x - 12.0)
		global_position.y = clampf(global_position.y, 0, viewport_size.y - 76.0)



func grab_window():
	GameManager.os.focus_window(self)
	header_grabbed = true
	mouse_grab_offset = get_viewport().get_mouse_position() - global_position

func release_window():
	header_grabbed = false


func resize_xp_bar(xp: float):
	xp_bar.size.x = xp_bar_max_width*xp
	if data.tier == 2: xp_bar.material.set_shader_parameter("xp", xp)


func level_up():
	
	if data.tier == 2 and data.permanent: return

	activePopup = upgrade_prefab.instantiate()
	if data.tier < 2:
		var target_window := WindowDB.window_data[data.upgrades[upgradeIndex]]
		activePopup.init(target_window, target_window.cost*randf_range(0.8,1.25)/2)
		activePopup.button.pressed.connect(upgrade)
	else:
		activePopup.init(null, content.net_worth*randf_range(0.8,1.25)*2)
		activePopup.button.pressed.connect(sell)
	
	add_child(activePopup)
	move_child(activePopup, 0)
	activePopup.position = Vector2(72, 64)
	var tween = create_tween()
	tween.tween_property(activePopup, "position", Vector2(72, -32), 1.0).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	tween.tween_interval(3.0)
	tween.tween_property(activePopup, "position", Vector2(72, 64), 5.0)
	tween.tween_callback(destroy_popup)

	AudioManager.play_sound_effect(AudioManager.SoundEffect.LEVEL_UP)

func upgrade():
	GameManager.make_money_alert(z_index, get_viewport().get_mouse_position(), -activePopup.money_amount)
	content.net_worth += activePopup.money_amount
	GameManager.upgrade_window(self, data.upgrades[upgradeIndex])
	AudioManager.play_sound_effect(AudioManager.SoundEffect.UPGRADE)

func sell():
	GameManager.focus_window(self)
	GameManager.make_money_explosion(z_index, global_position + size/2, activePopup.money_amount)
	GameManager.remove_window(self)
	AudioManager.play_sound_effect(AudioManager.SoundEffect.SELL)

func destroy_popup():
	activePopup.queue_free()
	activePopup = null
	upgradeIndex = wrapi(upgradeIndex + 1, 0, 2)
	content.xp = 0.5
