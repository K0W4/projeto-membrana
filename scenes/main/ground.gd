class_name Ground
extends Node2D
## Infinite floor: a checkerboard drawn once and re-centered on the target in steps
## of one pattern period (two tiles), so it never needs redrawing.

const TILE := 32
const COUNT := 16  ## tiles from center to edge: 512 px covers the 640x360 view plus margin

var color_a := Color.WHITE
var color_b := Color.WHITE
var target: Node2D


func setup(map: MapData, follow: Node2D) -> void:
	color_a = map.ground_color_a
	color_b = map.ground_color_b
	target = follow
	queue_redraw()


func _process(_delta: float) -> void:
	if target != null:
		var period := float(TILE * 2)
		global_position = (target.global_position / period).floor() * period


func _draw() -> void:
	for ix in range(-COUNT, COUNT):
		for iy in range(-COUNT, COUNT):
			var tint := color_a if posmod(ix + iy, 2) == 0 else color_b
			draw_rect(Rect2(ix * TILE, iy * TILE, TILE, TILE), tint)
