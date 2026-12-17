extends Node2D

# A tiny device mockup that shows one platform rule with one value.
# android: status bar height, ios: notch safe area, web: page focus.
# The app content starts at `top` (half scale); when it is too high it
# overlaps the system area, which is outlined in red.
# Draw area is 360 x 400 from this node's origin.

const Look = preload("res://scripts/look.gd")
const WIDE := 360.0
const SCALE := 0.5
const BODY := Color("15101f")
const RIM := Color("4a3d6b")
const SCREEN := Color("2a2140")
const LINES := Color("4c4068")

var kind := "android"
var top := 48.0
var focused := true
var kept := true
var stamp := 0.0:
	set(value):
		stamp = value
		queue_redraw()
var blink := true

func show_rule(next_kind: String, next_top: float, is_focused: bool, is_kept: bool) -> void:
	kind = next_kind
	top = next_top
	focused = is_focused
	kept = is_kept
	queue_redraw()

func _process(_delta: float) -> void:
	# Caret blink on a focused web page.
	if kind == "web" and focused:
		var on := int(Time.get_ticks_msec() / 500) % 2 == 0
		if on != blink:
			blink = on
			queue_redraw()

func _draw() -> void:
	if kind == "web":
		_browser()
	else:
		_phone()
	_value_line()
	if stamp > 0.0:
		_stamp()

func _phone() -> void:
	var notch := kind == "ios"
	var frame := Rect2((WIDE - 190) / 2, 0, 190, 380)
	draw_style_box(Look.box(BODY, RIM, 5, 34 if notch else 22), frame)
	var screen := frame.grow(-11)
	draw_style_box(Look.box(SCREEN, SCREEN, 0, 26 if notch else 12), screen)
	var system_h := (62.0 if notch else 48.0) * SCALE
	if notch:
		draw_style_box(Look.box(BODY, BODY, 0, 9), Rect2(screen.get_center().x - 34, screen.position.y + 7, 68, 18))
	else:
		draw_rect(Rect2(screen.position, Vector2(screen.size.x, system_h)), Color("1b1529"))
	_status_icons(screen, system_h, notch)
	_app(screen, screen.position.y + top * SCALE)
	if top * SCALE < system_h:
		_overlap(Rect2(screen.position, Vector2(screen.size.x, system_h)))
	_ruler(screen, top * SCALE, system_h)

func _status_icons(screen: Rect2, system_h: float, notch: bool) -> void:
	var base_y := screen.position.y + system_h * 0.5 + 5
	var left := screen.position.x + (18 if notch else 10)
	draw_string(Look.BODY_FONT, Vector2(left, base_y), "9:41", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.INK)
	var right := screen.end.x - (20 if notch else 12)
	draw_rect(Rect2(right - 14, base_y - 9, 14, 7), Look.INK, false, 1.0)
	draw_rect(Rect2(right - 12, base_y - 7, 9, 3), Look.KEPT)
	for i in 3:
		draw_rect(Rect2(right - 34 + i * 5, base_y - 3 - i * 2, 3, 3 + i * 2), Look.INK)

func _app(screen: Rect2, start_y: float) -> void:
	var bar := Rect2(screen.position.x, start_y, screen.size.x, 30)
	var colour := Look.ACCENT if kept else Look.ACCENT.darkened(0.15)
	draw_rect(bar, Color(colour, 0.92))
	draw_string(Look.BODY_FONT, Vector2(bar.position.x + 10, bar.position.y + 21), "My Game", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.INK)
	var y := bar.end.y + 14
	for i in 5:
		var width := screen.size.x - 28 - (i % 3) * 30
		draw_style_box(Look.box(LINES, LINES, 0, 3), Rect2(screen.position.x + 14, y, width, 10))
		y += 22
	var card := Rect2(screen.position.x + 14, y + 6, screen.size.x - 28, 90)
	draw_style_box(Look.box(Color("3a2e58"), LINES, 2, 6), card)
	draw_circle(card.get_center(), 16, Look.ACCENT.lightened(0.2))

func _overlap(zone: Rect2) -> void:
	draw_rect(zone, Color(Look.DENIED, 0.25))
	draw_rect(zone, Look.DENIED, false, 2.0)
	var x := zone.position.x
	while x < zone.end.x:
		draw_line(Vector2(x, zone.end.y), Vector2(minf(x + zone.size.y, zone.end.x), zone.position.y), Color(Look.DENIED, 0.6), 1.0)
		x += 10

# A bracket on the right edge: how far down the app content starts.
func _ruler(screen: Rect2, start: float, system_h: float) -> void:
	var x := screen.end.x + 22
	var y0 := screen.position.y
	var colour := Look.KEPT if start >= system_h else Look.DENIED
	draw_line(Vector2(x, y0), Vector2(x, y0 + maxf(start, 2.0)), colour, 2)
	draw_line(Vector2(x - 6, y0), Vector2(x + 6, y0), colour, 2)
	draw_line(Vector2(x - 6, y0 + start), Vector2(x + 6, y0 + start), colour, 2)
	draw_string(Look.BODY_FONT, Vector2(x + 10, y0 + start * 0.5 + 6), str(int(top)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, colour)

func _browser() -> void:
	var frame := Rect2(10, 60, WIDE - 20, 260)
	if focused:
		for i in 4:
			draw_style_box(Look.box(Color(0, 0, 0, 0), Color(Look.ACCENT, 0.55 - i * 0.12), 2, 12 + i * 3), frame.grow(3 + i * 3))
	draw_style_box(Look.box(BODY, RIM if not focused else Look.ACCENT, 3, 10), frame)
	for i in 3:
		draw_circle(Vector2(frame.position.x + 18 + i * 14, frame.position.y + 16), 4, [Look.DENIED, Color("f5c451"), Look.KEPT][i])
	var address := Rect2(frame.position.x + 66, frame.position.y + 7, frame.size.x - 80, 18)
	draw_style_box(Look.box(SCREEN, SCREEN, 0, 9), address)
	draw_string(Look.BODY_FONT, address.position + Vector2(10, 14), "localhost:8060", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Look.DIM)
	var page := Rect2(frame.position.x + 3, frame.position.y + 32, frame.size.x - 6, frame.size.y - 35)
	draw_rect(page, SCREEN)
	_page(page)

func _page(page: Rect2) -> void:
	draw_rect(Rect2(page.position.x, page.end.y - 40, page.size.x, 40), Color("3a2e58"))
	for i in 4:
		draw_rect(Rect2(page.position.x + 30 + i * 70, page.end.y - 70 - (i % 2) * 30, 40, 16), LINES)
	draw_circle(Vector2(page.position.x + 70, page.end.y - 56), 14, Look.ACCENT.lightened(0.2))
	var mid := page.get_center()
	if focused:
		draw_string(Look.BODY_FONT, Vector2(page.position.x, page.position.y + 36), "focused", HORIZONTAL_ALIGNMENT_CENTER, page.size.x, 32, Look.INK)
		if blink:
			draw_rect(Rect2(mid.x + 52, page.position.y + 14, 3, 26), Look.INK)
		return
	draw_rect(page, Color(0, 0, 0, 0.55))
	draw_style_box(Look.box(Color(Look.DENIED, 0.2), Look.DENIED, 2, 6), Rect2(mid.x - 90, mid.y - 30, 180, 44))
	draw_string(Look.BODY_FONT, Vector2(mid.x - 90, mid.y), "click to focus", HORIZONTAL_ALIGNMENT_CENTER, 180, 32, Look.INK)

func _value_line() -> void:
	var text := "focused" if focused else "unfocused"
	if kind == "android":
		text = "status bar top = %d" % int(top)
	elif kind == "ios":
		text = "notch top = %d" % int(top)
	draw_string(Look.BODY_FONT, Vector2(0, 396), text, HORIZONTAL_ALIGNMENT_CENTER, WIDE, 32, Look.DIM)

# Round badge with a tick or a cross, scaled in by the `stamp` tween.
func _stamp() -> void:
	var colour := Look.KEPT if kept else Look.DENIED
	# Left of a phone (the ruler is on its right), above a browser.
	var centre := Vector2(WIDE * 0.5, 22) if kind == "web" else Vector2(40, 40)
	draw_set_transform(centre, 0.0, Vector2.ONE * stamp)
	draw_circle(Vector2.ZERO, 30, colour)
	draw_arc(Vector2.ZERO, 30, 0, TAU, 32, Look.BASE, 3)
	if kept:
		draw_polyline(PackedVector2Array([Vector2(-13, 1), Vector2(-4, 11), Vector2(14, -10)]), Look.BASE, 6)
	else:
		draw_line(Vector2(-11, -11), Vector2(11, 11), Look.BASE, 6)
		draw_line(Vector2(11, -11), Vector2(-11, 11), Look.BASE, 6)
	draw_set_transform(Vector2.ZERO)
