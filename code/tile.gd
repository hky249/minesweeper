extends Control

signal clicked(tile: Node)
signal flag_changed(flagged: bool)

const FLAG_ICON := preload("res://assets/icons/flag.svg")
const MINE_ICON := preload("res://assets/icons/mine.svg")

const STATE_HIDDEN := &"hidden"
const STATE_HOVER := &"hover"
const STATE_REVEALED := &"revealed"
const STATE_MINE := &"mine"

const TILE_RADIUS := 6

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

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	num.add_theme_color_override("font_color", Color.WHITE)
	_refresh()

func _on_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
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
	else:
		icon.texture = null
		icon.modulate = Color.WHITE

	_refresh()
	flag_changed.emit(is_flagged)

func reveal():
	if is_revealed or is_flagged:
		return
	is_revealed = true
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

## Win screen: mark a remaining mine with a flag instead of showing the bomb.
func show_flag() -> void:
	locked = true
	is_flagged = true
	is_revealed = false
	icon.texture = FLAG_ICON
	icon.modulate = Palette.FLAG
	num.text = ""
	_apply_state(STATE_HIDDEN)

## Loss screen: a flag that was planted on a safe tile.
func mark_wrong_flag() -> void:
	locked = true
	is_flagged = false
	is_revealed = true
	icon.texture = FLAG_ICON
	icon.modulate = Palette.WRONG_FLAG
	num.text = ""
	_apply_state(STATE_REVEALED)

func lock() -> void:
	locked = true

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

static func _build_styles() -> void:
	_styles[STATE_HIDDEN] = Palette.rounded_box(Palette.TILE_HIDDEN, Palette.TILE_HIDDEN_BORDER, TILE_RADIUS)
	_styles[STATE_HOVER] = Palette.rounded_box(Palette.TILE_HOVER, Palette.TILE_HOVER_BORDER, TILE_RADIUS)
	_styles[STATE_REVEALED] = Palette.rounded_box(Palette.TILE_REVEALED, Palette.TILE_REVEALED_BORDER, TILE_RADIUS - 2)
	_styles[STATE_MINE] = Palette.rounded_box(Palette.TILE_MINE, Palette.TILE_MINE_BORDER, TILE_RADIUS - 2)
