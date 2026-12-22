extends Control

const GRID_SIZE = 10
const TILE_SCENE = preload("res://scene/tile.tscn")
const MINE_COUNT = 15

# Motion tuning
const REVEAL_STEP := 0.018       # seconds between flood-fill ripple rings
const MINE_STAGGER := 0.045      # seconds between mines revealed on a loss
const CELEBRATE_STEP := 0.022    # seconds between celebration wave rings
const SHAKE_STRENGTH := 10.0
const SHAKE_TIME := 0.28
const OVERLAY_DELAY_WIN := 0.8
const OVERLAY_DELAY_LOSE := 1.0

var tiles: Array = []
var mine_remain: int = MINE_COUNT
var game_over: bool = false
var first_click: bool = true

@onready var grid: GridContainer = $VBoxContainer/BoardCenter/BoardFrame/grid
@onready var UI: PanelContainer = $VBoxContainer/HUDMargin/HUDCenter/HUD
@onready var overlay: Control = $Overlay
@onready var end_card: PanelContainer = $Overlay/OverlayCenter/EndCard
@onready var end_title: Label = $Overlay/OverlayCenter/EndCard/EndVBox/EndTitle
@onready var end_detail: Label = $Overlay/OverlayCenter/EndCard/EndVBox/EndDetail
@onready var again_button: Button = $Overlay/OverlayCenter/EndCard/EndVBox/AgainButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_apply_theme()
	_style_overlay()
	_init_grid()
	_connect_signals()
	UI._change_mine_count(mine_remain)
	again_button.pressed.connect(_on_again_pressed)

func _apply_theme() -> void:
	$background.color = Palette.BACKGROUND
	var frame := Palette.rounded_box(Palette.BOARD_FRAME, Palette.BOARD_FRAME_BORDER, Palette.BOARD_RADIUS)
	frame.set_content_margin_all(Palette.BOARD_PADDING)
	$VBoxContainer/BoardCenter/BoardFrame.add_theme_stylebox_override("panel", frame)

func _style_overlay() -> void:
	overlay.visible = false
	$Overlay/Dim.color = Palette.OVERLAY_DIM

	var card := Palette.rounded_box(Palette.OVERLAY_CARD, Palette.OVERLAY_CARD_BORDER, Palette.OVERLAY_RADIUS)
	card.set_content_margin_all(Palette.OVERLAY_PADDING)
	end_card.add_theme_stylebox_override("panel", card)

	end_title.add_theme_color_override("font_color", Palette.HUD_TEXT)
	end_title.add_theme_font_size_override("font_size", 46)
	end_detail.add_theme_color_override("font_color", Palette.HUD_MUTED)
	end_detail.add_theme_font_size_override("font_size", 22)

	again_button.add_theme_stylebox_override("normal", _button_box(Palette.TILE_HIDDEN, Palette.TILE_HIDDEN_BORDER))
	again_button.add_theme_stylebox_override("hover", _button_box(Palette.TILE_HOVER, Palette.TILE_HOVER_BORDER))
	again_button.add_theme_stylebox_override("pressed", _button_box(Palette.TILE_REVEALED, Palette.TILE_REVEALED_BORDER))
	again_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		again_button.add_theme_color_override(color_name, Palette.HUD_TEXT)
	again_button.add_theme_font_size_override("font_size", 24)
	again_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _button_box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := Palette.rounded_box(fill, border, 10)
	box.content_margin_left = 28
	box.content_margin_right = 28
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box

func _init_grid():
	for i in range(GRID_SIZE):
		var temp = []
		for j in range(GRID_SIZE):
			var tile = TILE_SCENE.instantiate()
			grid.add_child(tile)
			temp.append(tile)
		tiles.append(temp)

func _connect_signals():
	for i in tiles:
		for j in i:
			j.clicked.connect(_on_tile_clicked)
			j.flag_changed.connect(_on_flag_changed)

func _on_flag_changed(flagged: bool):
	if game_over:
		return

	if flagged:
		mine_remain -= 1
	else:
		mine_remain += 1

	print("number of mines remaining: ", mine_remain)
	UI._change_mine_count(mine_remain)

func _on_tile_clicked(tile: Control):
	if game_over:
		return

	if first_click:
		_place_mines(tile)
		first_click = false
		_calculate_nearby_mines()
		UI._start_timer(true)

	if tile.is_mine:
		_game_over(false, tile)
		return

	var pending: Array = [[tile, 0]]
	while len(pending) > 0 and not game_over:
		var entry: Array = pending.pop_front()
		var next: Array = _reveal_tile(entry[0], entry[1])
		for neighbor in next:
			pending.append([neighbor, entry[1] + 1])

func _reveal_tile(tile: Control, depth: int = 0):
	if tile.is_flagged or tile.is_revealed or game_over:
		return []

	tile.reveal(depth * REVEAL_STEP)
	var need_reveal: Array = []

	if !tile.is_mine and tile.near_mines == 0:
		var y
		var x
		for i in range(len(tiles)):
			for j in range(len(tiles[i])):
				if tiles[i][j] == tile:
					y = i
					x = j

		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				if dy == 0 and dx == 0:
					continue

				if y+dy >= GRID_SIZE or y+dy < 0 or x+dx >= GRID_SIZE or x+dx < 0:
					continue

				if !tiles[y+dy][x+dx].is_mine and !tiles[y+dy][x+dx].is_revealed:
					need_reveal.append(tiles[y+dy][x+dx])

	_check_victory()
	if need_reveal != null:
		return need_reveal
	else: return []

func _place_mines(init_tile: Control):
	var init_y
	var init_x
	for i in range(len(tiles)):
		for j in range(len(tiles[i])):
			if tiles[i][j] == init_tile:
				init_y = i
				init_x = j

	var placed_mine = 0

	var rng = RandomNumberGenerator.new()
	rng.randomize()

	while placed_mine < MINE_COUNT:
		var random_x = rng.randi_range(0, len(tiles) - 1)
		var random_y = rng.randi_range(0, len(tiles) - 1)
		if random_y in [init_y-1, init_y, init_y+1] and random_x in [init_x-1, init_x, init_x+1]:
			continue
		if (!tiles[random_y][random_x].is_mine):
			tiles[random_y][random_x].is_mine = true
			placed_mine += 1

func _calculate_nearby_mines():
	for i in range(GRID_SIZE):
		for j in range(GRID_SIZE):
			var tile = tiles[i][j]
			if tile.is_mine:
				continue
			for di in [-1, 0, 1]:
				for dj in [-1, 0, 1]:
					if di == 0 and dj == 0:
						continue

					if i+di >= GRID_SIZE or i+di < 0 or j+dj >= GRID_SIZE or j+dj < 0:
						continue
					if tiles[i+di][j+dj].is_mine:
						tile.near_mines += 1

func _check_victory():
	var unrevealed_safe: int = 0

	for i in tiles:
		for j in i:
			if !j.is_revealed and !j.is_mine:
				unrevealed_safe += 1

	if unrevealed_safe == 0:
		_game_over(true)

func _game_over(winning: bool, exploded: Control = null):
	game_over = true
	UI._start_timer(false)
	if winning:
		print("you win")
	else:
		print("you lose")

	var hidden_mines: Array = []
	for i in range(GRID_SIZE):
		for j in range(GRID_SIZE):
			var tile = tiles[i][j]
			tile.lock()
			if winning:
				if tile.is_mine:
					tile.show_flag()
			elif tile.is_flagged and not tile.is_mine:
				tile.mark_wrong_flag()
			elif tile == exploded:
				tile.explode()
			else:
				tile.is_flagged = false
				if tile.is_mine:
					hidden_mines.append([tile, i, j])
				else:
					tile.reveal()

	if winning:
		_celebrate()
		_show_overlay_later(true, OVERLAY_DELAY_WIN)
	else:
		if exploded != null:
			_shake()
		_reveal_mines_late(hidden_mines, exploded)
		_show_overlay_later(false, OVERLAY_DELAY_LOSE)

func _reveal_mines_late(hidden_mines: Array, exploded: Control) -> void:
	var origin := Vector2i(-1, -1)
	for i in range(GRID_SIZE):
		for j in range(GRID_SIZE):
			if tiles[i][j] == exploded:
				origin = Vector2i(i, j)

	hidden_mines.sort_custom(func(a, b): return _dist_sq(a, origin) < _dist_sq(b, origin))
	for k in range(hidden_mines.size()):
		hidden_mines[k][0].is_flagged = false
		hidden_mines[k][0].reveal(MINE_STAGGER * (k + 1))

func _dist_sq(entry: Array, origin: Vector2i) -> int:
	var dx: int = entry[1] - origin.x
	var dy: int = entry[2] - origin.y
	return dx * dx + dy * dy

func _celebrate() -> void:
	for i in range(GRID_SIZE):
		for j in range(GRID_SIZE):
			tiles[i][j].celebrate(CELEBRATE_STEP * (i + j))

func _shake() -> void:
	var content: Control = $VBoxContainer
	var base := content.position
	var t := create_tween()
	var steps := 6
	for step in range(steps):
		var strength: float = SHAKE_STRENGTH * (1.0 - float(step) / steps)
		var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		t.tween_property(content, "position", base + offset, SHAKE_TIME / steps)
	t.tween_property(content, "position", base, 0.06)

func _show_overlay_later(winning: bool, delay: float) -> void:
	var t := create_tween()
	t.tween_interval(delay)
	t.tween_callback(_show_overlay.bind(winning))

func _show_overlay(winning: bool) -> void:
	end_title.text = "You win!" if winning else "Boom!"
	end_title.add_theme_color_override("font_color", Palette.TITLE_WIN if winning else Palette.TITLE_LOSE)
	end_detail.text = "Time " + UI.elapsed_text()
	overlay.visible = true
	overlay.modulate.a = 0.0
	await get_tree().process_frame
	end_card.pivot_offset = end_card.size / 2.0
	end_card.scale = Vector2(0.9, 0.9)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(overlay, "modulate:a", 1.0, 0.22)
	t.tween_property(end_card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_again_pressed() -> void:
	get_tree().reload_current_scene()
