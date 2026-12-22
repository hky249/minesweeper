class_name Palette
extends RefCounted

## Modern-flat palette for the minesweeper board.
## Every colour and rounded box the game draws is defined here, so restyling
## the whole look is a single-file edit.

const BACKGROUND := Color("161a21")

# Board frame
const BOARD_FRAME := Color("1f2530")
const BOARD_FRAME_BORDER := Color("2c3542")
const BOARD_PADDING := 12
const BOARD_RADIUS := 14

# Tiles
const TILE_HIDDEN := Color("465063")
const TILE_HIDDEN_BORDER := Color("5a6579")
const TILE_HOVER := Color("55617a")
const TILE_HOVER_BORDER := Color("6c7a94")
const TILE_REVEALED := Color("252c37")
const TILE_REVEALED_BORDER := Color("1c222b")
const TILE_MINE := Color("c0392b")
const TILE_MINE_BORDER := Color("8f2a20")

# Icons (white source art, tinted with these through modulate)
const FLAG := Color("e8b33a")
const MINE_ICON := Color("f6e7c1")
const WRONG_FLAG := Color("ff6b6b")

# HUD
const HUD_PANEL := Color("1f2530")
const HUD_PANEL_BORDER := Color("2c3542")
const HUD_RADIUS := 14
const HUD_PADDING := 14
const HUD_TEXT := Color("e6eaf0")
const HUD_MUTED := Color("8a93a6")

# Numbers 1-8: classic hues retuned for a dark revealed tile.
const NUMBER_COLORS := {
	1: Color("4fa3ff"),
	2: Color("4cd07d"),
	3: Color("ff6b6b"),
	4: Color("a98bff"),
	5: Color("f5a65b"),
	6: Color("3fd0c9"),
	7: Color("e6eaf0"),
	8: Color("9aa3b2"),
}


static func number_color(count: int) -> Color:
	return NUMBER_COLORS.get(count, HUD_TEXT)


static func rounded_box(fill: Color, border: Color, radius: int, border_width: int = 1) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	return box
