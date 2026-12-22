extends Control

const GRID_SIZE = 10
const TILE_SCENE = preload("res://scene/tile.tscn")
const MINE_COUNT = 15

var tiles: Array = []
var mine_remain: int = MINE_COUNT
var game_over: bool = false
var first_click: bool = true

@onready var grid: GridContainer = $VBoxContainer/BoardCenter/BoardFrame/grid
@onready var UI: PanelContainer = $VBoxContainer/HUDMargin/HUDCenter/HUD

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_apply_theme()
	_init_grid()
	_connect_signals()
	UI._change_mine_count(mine_remain)

func _apply_theme() -> void:
	$background.color = Palette.BACKGROUND
	var frame := Palette.rounded_box(Palette.BOARD_FRAME, Palette.BOARD_FRAME_BORDER, Palette.BOARD_RADIUS)
	frame.set_content_margin_all(Palette.BOARD_PADDING)
	$VBoxContainer/BoardCenter/BoardFrame.add_theme_stylebox_override("panel", frame)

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

	var need_reveal = _reveal_tile(tile)
	if tile.is_mine:
		_game_over(false)

	while len(need_reveal) > 0:
		need_reveal.append_array(_reveal_tile(need_reveal[0]))
		need_reveal.pop_at(0)

func _reveal_tile(tile: Control):
	if tile.is_flagged or tile.is_revealed or game_over:
		return []

	tile.reveal()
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

func _game_over(winning: bool):
	game_over = true
	UI._start_timer(false)
	if winning:
		print("you win")
	else:
		print("you lose")

	for i in tiles:
		for j in i:
			j.lock()
			if winning:
				if j.is_mine:
					j.show_flag()
			elif j.is_flagged and not j.is_mine:
				j.mark_wrong_flag()
			else:
				j.is_flagged = false
				j.reveal()
