extends SubViewportContainer

var started: bool = false
var elapsed_time: float = 0

@onready var timer: Label = $UI/Timer
@onready var MineCount: Label = $UI/MineCount
@onready var MineIcon: TextureRect = $UI/MineIcon

func _ready() -> void:
	timer.add_theme_color_override("font_color", Palette.HUD_TEXT)
	MineCount.add_theme_color_override("font_color", Palette.HUD_TEXT)
	MineIcon.modulate = Palette.FLAG

func _change_mine_count(count: int):
	MineCount.text = str(count).pad_zeros(2)

func _start_timer(start: bool):
	elapsed_time = 0
	started = start

func _process(delta: float) -> void:
	if started:
		elapsed_time += delta
		var total_seconds := int(elapsed_time)
		var minutes := total_seconds / 60
		var seconds := total_seconds % 60
		timer.text = "%02d:%02d" % [minutes, seconds]
