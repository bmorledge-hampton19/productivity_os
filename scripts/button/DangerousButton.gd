class_name Dangerous_Button extends OSButton

const NORMAL_COLOR := Color(0x272727ff)
const DANGER_COLOR := Color.RED

var in_danger: bool
const MAX_DANGER_TIME := 5.0
var danger_timer: float

var anchor: Vector2

# Called when the node enters the scene tree for the first time.
func _ready():
	super._ready()
	anchor = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	super._process(delta)
	if progress == 1.0:
		if not in_danger:
			in_danger = true
			danger_timer = 0

		danger_timer += delta
		progress_bar.color = lerp(NORMAL_COLOR, DANGER_COLOR, danger_timer/MAX_DANGER_TIME)
		if danger_timer > MAX_DANGER_TIME:
			progress = 0
			lose_money(10, global_position + Vector2(-16, -7))
	else:
		in_danger = false
		progress_bar.color = NORMAL_COLOR

