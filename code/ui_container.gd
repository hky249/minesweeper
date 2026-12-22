extends PanelContainer

var started: bool = false
var elapsed_time: float = 0

@onready var timer: Label = $HBoxContainer/Timer
@onready var MineCount: Label = $HBoxContainer/MineCount
@onready var MineIcon: TextureRect = $HBoxContainer/MineIcon

func _ready() -> void:
	var panel := Palette.rounded_box(Palette.HUD_PANEL, Palette.HUD_PANEL_BORDER, Palette.HUD_RADIUS)
	panel.set_content_margin_all(Palette.HUD_PADDING)
	add_theme_stylebox_override("panel", panel)
	timer.add_theme_color_override("font_color", Palette.HUD_TEXT)
	MineCount.add_theme_color_override("font_color", Palette.HUD_TEXT)
	MineIcon.modulate = Palette.MINE_ICON

func _change_mine_count(count: int):
	MineCount.text = str(max(count, 0)).pad_zeros(3)

func _start_timer(start: bool):
	elapsed_time = 0
	started = start

func elapsed_text() -> String:
	return timer.text

func _process(delta: float) -> void:
	if started:
		elapsed_time += delta
		var total_seconds := int(elapsed_time)
		var minutes := total_seconds / 60
		var seconds := total_seconds % 60
		timer.text = "%02d:%02d" % [minutes, seconds]
