extends Control

const GRID_SIZE = 10
const TILE_SCENE = preload("res://scene/tile.tscn")

var tiles: Array = []

@onready var grid: GridContainer = $GridContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_init_grid()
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
