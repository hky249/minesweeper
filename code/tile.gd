extends Control

signal clicked(tile: Node)
signal flag_changed(flagged: bool)

@onready var bg: ColorRect = $ColorRect
@onready var num: Label = $NumLabel

var is_revealed: bool = false
var is_mine: bool = false
var is_flagged: bool = false
var near_mines: int = 0

func _on_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(self)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_flag()

func toggle_flag():
	if is_revealed:
		return
	is_flagged = !is_flagged
	
	if is_flagged:
		num.text = "🚩"
	else:
		num.text = ""
	
	flag_changed.emit(is_flagged)

func reveal():
	if is_revealed or is_flagged:
		return
	else:
		is_revealed = true

	if is_mine:
		bg.color = Color(0.8, 0.0, 0.0, 1.0)
		num.text = "💣"

	else:
		bg.color = Color(0.486, 0.486, 0.486, 1.0)

		if near_mines > 0:
			num.text = str(near_mines)

			match near_mines:
				1: num.modulate = Color(0.0, 0.0, 1.0, 1.0)
				2: num.modulate = Color(0.0, 0.5, 0.0, 1.0)
				3: num.modulate = Color(1.0, 0.0, 0.0, 1.0)
				4: num.modulate = Color(0.0, 0.5, 0.0, 1.0)
				5: num.modulate = Color(0.0, 0.0, 0.5, 1.0)
				6: num.modulate = Color(0.5, 0.0, 0.0, 1.0)
				7: num.modulate = Color(0.0, 0.5, 0.5, 1.0)
				8: num.modulate = Color(0.0, 0.0, 0.0, 1.0)
				9: num.modulate = Color(0.5, 0.5, 0.5, 1.0)
