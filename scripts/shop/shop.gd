class_name Shop extends WindowContent

@export var purchasable_container: GridContainer
@export var purchasable_prefab: PackedScene
@export var max_purchasables: int

@export var progress_bar: ColorRect
@export var refresh_time: float

var purchasables: Array[Purchasable]

var progress_bar_max_width: float

var time_since_last_refresh: float:
	set(value):
		time_since_last_refresh = value
		progress_bar.size.x = progress_bar_max_width*(1-time_since_last_refresh/refresh_time)

# Called when the node enters the scene tree for the first time.
func _ready():
	progress_bar_max_width = progress_bar.size.x
	refresh_shop()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	time_since_last_refresh += delta
	if time_since_last_refresh > refresh_time: refresh_shop()

@warning_ignore("unused_parameter")
func on_upgrade(old_window: OSWindow):
	GameManager.shop = self

func refresh_shop():
	for purchasable in purchasables:
		purchasable.queue_free()
	purchasables.clear()

	var potential_purchasables := WindowDB.get_purchasable_windows(GameManager.rank)
	for i in max_purchasables:
		var new_purchasable: Purchasable = purchasable_prefab.instantiate()
		new_purchasable.init(potential_purchasables.pick_random())
		new_purchasable.pressed.connect(func(): attempt_purchase(new_purchasable))
		purchasable_container.add_child(new_purchasable)
		purchasables.append(new_purchasable)
		add_focus_candidates([new_purchasable])
	
	time_since_last_refresh = 0


func attempt_purchase(purchasable: Purchasable):
	if purchasable.sold: return
	GameManager.add_window(purchasable.window_data.id)
	lose_money(purchasable.cost, get_viewport().get_mouse_position(), false, AudioManager.SoundEffect.BUY)
	xp += 0.102 - 0.051*window.data.tier
	purchasable.sell()
