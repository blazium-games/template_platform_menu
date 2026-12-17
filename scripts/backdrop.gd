extends Node2D

# Hub-coloured backdrop: base fill, a faint dot grid, a soft accent glow,
# and the accent strip along the top edge.

const Look = preload("res://scripts/look.gd")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Look.BASE)
	for i in 8:
		draw_circle(Vector2(1120, 120), 420 - i * 48, Color(Look.ACCENT, 0.025))
	for x in range(16, 1280, 32):
		for y in range(16, 720, 32):
			draw_rect(Rect2(x, y, 2, 2), Color(Look.INK, 0.05))
	draw_rect(Rect2(0, 0, 1280, 6), Look.ACCENT)
