extends Control

signal clicked(tile: Node)

@onready var bg: ColorRect = $ColorRect

var is_revealed = false
var is_mine = false

func _on_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(self)

func reveal():
	if is_revealed:
		return
	else:
		is_revealed = true
	
	if is_mine:
		bg.color = Color(0.8, 0.0, 0.0, 1.0)
	else:
		bg.color = Color(0.486, 0.486, 0.486, 1.0)
