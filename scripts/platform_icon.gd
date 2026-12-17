extends Node2D

# A small line icon per platform, drawn around this node's origin (about 48 px).
# android: phone with a status bar, ios: phone with a notch, web: a globe.

const Look = preload("res://scripts/look.gd")

@export var kind := "android":
	set(value):
		kind = value
		queue_redraw()
@export var tint := Color("efe9f7"):
	set(value):
		tint = value
		queue_redraw()

func _draw() -> void:
	if kind == "web":
		_globe()
	elif kind == "android" or kind == "ios":
		_phone()
	else:
		_cross()

func _phone() -> void:
	var radius := 4 if kind == "android" else 8
	draw_style_box(Look.box(Color(0, 0, 0, 0), tint, 3, radius), Rect2(-14, -23, 28, 46))
	if kind == "android":
		draw_rect(Rect2(-11, -20, 22, 6), tint)
		draw_rect(Rect2(-5, 15, 10, 3), tint)
	else:
		draw_style_box(Look.box(tint, tint, 0, 3), Rect2(-6, -19, 12, 5))
		draw_rect(Rect2(-6, 16, 12, 2), tint)

func _globe() -> void:
	draw_arc(Vector2.ZERO, 21, 0, TAU, 32, tint, 3)
	draw_line(Vector2(-21, 0), Vector2(21, 0), tint, 2)
	draw_line(Vector2(0, -21), Vector2(0, 21), tint, 2)
	var points := PackedVector2Array()
	for i in 33:
		var angle := TAU * i / 32.0
		points.append(Vector2(cos(angle) * 9, sin(angle) * 21))
	draw_polyline(points, tint, 2)
	draw_line(Vector2(-18, -10), Vector2(18, -10), tint, 2)
	draw_line(Vector2(-18, 10), Vector2(18, 10), tint, 2)

func _cross() -> void:
	draw_arc(Vector2.ZERO, 21, 0, TAU, 32, tint, 3)
	draw_line(Vector2(-9, -9), Vector2(9, 9), tint, 4)
	draw_line(Vector2(9, -9), Vector2(-9, 9), tint, 4)
