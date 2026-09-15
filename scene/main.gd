extends Control

const GRID_SIZE = 10
const TILE_SCENE = preload("res://scene/tile.tscn")
const MINE_COUNT = 15

var tiles: Array = []

@onready var grid: GridContainer = $GridContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_init_grid()
	_place_mines()
	_connect_signals()

func _init_grid():
	for i in range(GRID_SIZE*GRID_SIZE):
		var tile = TILE_SCENE.instantiate()
		tile.custom_minimum_size = Vector2(50, 50)
		grid.add_child(tile)
		tiles.append(tile)
	
func _connect_signals():
	for tile in tiles:
		tile.clicked.connect(_on_tile_clicked)

func _on_tile_clicked(tile: Control):
	tile.reveal()

func _place_mines():
	var placed_mine = 0
	
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	while placed_mine < MINE_COUNT:
		var random_index = rng.randi_range(0, len(tiles) - 1)
		if (!tiles[random_index].is_mine):
			tiles[random_index].is_mine = true
			placed_mine += 1
