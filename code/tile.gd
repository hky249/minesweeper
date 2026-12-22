extends Control

signal clicked(tile: Node)
signal flag_changed(flagged: bool)

const FLAG_ICON := preload("res://assets/icons/flag.svg")
const MINE_ICON := preload("res://assets/icons/mine.svg")

const STATE_HIDDEN := &"hidden"
const STATE_HOVER := &"hover"
const STATE_REVEALED := &"revealed"
const STATE_MINE := &"mine"
const STATE_FLASH := &"flash"

const TILE_RADIUS := 6

const REVEAL_START_SCALE := 0.86
const REVEAL_POP_TIME := 0.16
const FLAG_PEAK_SCALE := 1.16
const UNFLAG_PEAK_SCALE := 0.92
const PRESS_SCALE := 0.94
const PRESS_TIME := 0.05
const PULSE_UP_TIME := 0.09
const PULSE_DOWN_TIME := 0.13
const EXPLODE_PEAK_SCALE := 1.15
const EXPLODE_FLASH_TIME := 0.1
const CELEBRATE_PEAK_SCALE := 1.08

static var _styles: Dictionary = {}

@onready var bg: Panel = $Bg
@onready var icon: TextureRect = $Icon
@onready var num: Label = $NumLabel

var is_revealed: bool = false
var is_mine: bool = false
var is_flagged: bool = false
var near_mines: int = 0
var locked: bool = false

var _hovered: bool = false
var _scale_tween: Tween
var _pending_reveal: Tween

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	num.add_theme_color_override("font_color", Color.WHITE)
	_refresh()

func _on_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if not locked and not is_revealed:
				_press()
			clicked.emit(self)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_flag()

func _on_mouse_entered() -> void:
	_hovered = true
	_refresh()

func _on_mouse_exited() -> void:
	_hovered = false
	_refresh()

func toggle_flag():
	if is_revealed or locked:
		return
	is_flagged = !is_flagged

	if is_flagged:
		icon.texture = FLAG_ICON
		icon.modulate = Palette.FLAG
		_pulse(FLAG_PEAK_SCALE)
	else:
		icon.texture = null
		icon.modulate = Color.WHITE
		_pulse(UNFLAG_PEAK_SCALE)

	_refresh()
	flag_changed.emit(is_flagged)

func reveal(delay: float = 0.0):
	if is_revealed or is_flagged:
		return
	is_revealed = true

	if delay > 0.0:
		_kill_pending_reveal()
		_pending_reveal = create_tween()
		_pending_reveal.tween_interval(delay)
		_pending_reveal.tween_callback(_show_revealed)
	else:
		_show_revealed()

func _show_revealed() -> void:
	_pending_reveal = null
	num.text = ""
	num.modulate = Color.WHITE

	if is_mine:
		icon.texture = MINE_ICON
		icon.modulate = Palette.MINE_ICON
		_apply_state(STATE_MINE)
	else:
		icon.texture = null
		icon.modulate = Color.WHITE
		if near_mines > 0:
			num.text = str(near_mines)
			num.modulate = Palette.number_color(near_mines)
		_apply_state(STATE_REVEALED)

	_reveal_pop()

func explode() -> void:
	_kill_pending_reveal()
	locked = true
	is_revealed = true
	num.text = ""
	num.modulate = Color.WHITE
	icon.texture = MINE_ICON
	icon.modulate = Palette.MINE_ICON
	_apply_state(STATE_FLASH)
	_pulse(EXPLODE_PEAK_SCALE)
	var t := create_tween()
	t.tween_interval(EXPLODE_FLASH_TIME)
	t.tween_callback(_apply_state.bind(STATE_MINE))

func show_flag() -> void:
	_kill_pending_reveal()
	locked = true
	is_flagged = true
	is_revealed = false
	icon.texture = FLAG_ICON
	icon.modulate = Palette.FLAG
	num.text = ""
	_apply_state(STATE_HIDDEN)

func mark_wrong_flag() -> void:
	_kill_pending_reveal()
	locked = true
	is_flagged = false
	is_revealed = true
	icon.texture = FLAG_ICON
	icon.modulate = Palette.WRONG_FLAG
	num.text = ""
	_apply_state(STATE_REVEALED)

func lock() -> void:
	locked = true

func celebrate(delay: float) -> void:
	var t := create_tween()
	t.tween_interval(delay)
	t.tween_callback(_bounce)

func _refresh() -> void:
	if is_revealed:
		return
	if not locked and _hovered:
		_apply_state(STATE_HOVER)
	else:
		_apply_state(STATE_HIDDEN)

func _apply_state(state: StringName) -> void:
	if _styles.is_empty():
		_build_styles()
	bg.add_theme_stylebox_override("panel", _styles[state])

func _kill_pending_reveal() -> void:
	if _pending_reveal:
		_pending_reveal.kill()
		_pending_reveal = null

func _kill_scale_tween() -> void:
	if _scale_tween:
		_scale_tween.kill()
		_scale_tween = null

func _press() -> void:
	pivot_offset = size / 2.0
	_kill_scale_tween()
	_scale_tween = create_tween()
	_scale_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_scale_tween.tween_property(self, "scale", Vector2(PRESS_SCALE, PRESS_SCALE), PRESS_TIME)

func _reveal_pop() -> void:
	pivot_offset = size / 2.0
	_kill_scale_tween()
	scale = Vector2(REVEAL_START_SCALE, REVEAL_START_SCALE)
	_scale_tween = create_tween()
	_scale_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_scale_tween.tween_property(self, "scale", Vector2.ONE, REVEAL_POP_TIME)

func _pulse(peak: float) -> void:
	pivot_offset = size / 2.0
	_kill_scale_tween()
	_scale_tween = create_tween()
	_scale_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_scale_tween.tween_property(self, "scale", Vector2(peak, peak), PULSE_UP_TIME)
	_scale_tween.tween_property(self, "scale", Vector2.ONE, PULSE_DOWN_TIME)

func _bounce() -> void:
	_pulse(CELEBRATE_PEAK_SCALE)

static func _build_styles() -> void:
	_styles[STATE_HIDDEN] = Palette.rounded_box(Palette.TILE_HIDDEN, Palette.TILE_HIDDEN_BORDER, TILE_RADIUS)
	_styles[STATE_HOVER] = Palette.rounded_box(Palette.TILE_HOVER, Palette.TILE_HOVER_BORDER, TILE_RADIUS)
	_styles[STATE_REVEALED] = Palette.rounded_box(Palette.TILE_REVEALED, Palette.TILE_REVEALED_BORDER, TILE_RADIUS - 2)
	_styles[STATE_MINE] = Palette.rounded_box(Palette.TILE_MINE, Palette.TILE_MINE_BORDER, TILE_RADIUS - 2)
	_styles[STATE_FLASH] = Palette.rounded_box(Palette.TILE_FLASH, Palette.TILE_FLASH, TILE_RADIUS - 2)
