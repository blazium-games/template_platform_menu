extends Node

# Scripted walk through the menu for the preview video and a quick smoke check.
# Run: blazium --path . res://tools/capture/capture.tscn
# It opens the real opener, presses the real input actions, reads the board
# labels, prints PASS or FAIL per check, then quits. Nothing runs in the editor.
# DEMO_NO_CAPTIONS=1 hides the caption line (for clean header frames).

const Rules = preload("res://scripts/rules.gd")
const OPENER := "res://scenes/opener.tscn"
const BOARD := "res://scenes/board.tscn"

var note: Label
var misses := 0

# Drop the real mouse so a hovering cursor cannot change the recording.
func _input(event: InputEvent) -> void:
	if event is InputEventMouse and not event.has_meta("demo"):
		get_viewport().set_input_as_handled()

func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var strip := ColorRect.new()
	strip.color = Color(0.137, 0.11, 0.216, 0.92)
	strip.position = Vector2(0, 676)
	strip.size = Vector2(1280, 44)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(strip)
	note = Label.new()
	note.position = Vector2(80, 676)
	note.size = Vector2(1120, 40)
	note.add_theme_font_override("font", load("res://assets/font_m5x7/m5x7.ttf"))
	note.add_theme_font_size_override("font_size", 32)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(note)
	layer.visible = OS.get_environment("DEMO_NO_CAPTIONS") != "1"
	_walk.call_deferred()

func _walk() -> void:
	# The driver stays at the root; the opener becomes the current scene,
	# so change_scene_to_file swaps it without freeing the driver.
	var sheet: Node = load(OPENER).instantiate()
	get_tree().root.add_child(sheet)
	get_tree().current_scene = sheet
	_say("Platform Menu: W and S move the highlight")
	await _hold(1.0)
	await _tap("stride_south")
	_check(_row() == 1, "south moves to iOS")
	await _tap("stride_south")
	_check(_row() == 2, "south moves to Web")
	await _tap("stride_south")
	_check(_row() == 0, "south wraps to Android")
	await _tap("stride_north")
	_check(_row() == 2, "north wraps to Web")
	await _tap("stride_north")
	await _tap("stride_north")
	_check(_row() == 0, "back on Android")
	_say("F opens the highlighted example")
	await _hold(0.6)
	await _tap("primary")
	await _board("android", "Android: status bar top 48 kept, top 0 rejected")
	await _tap("primary")
	_check(_scene_is(OPENER), "F on the board returns to the sheet")
	_say("Left click on a row opens that row")
	await _hold(0.6)
	await _click(Vector2(300, 360))
	await _board("ios", "iOS: notch top 62 kept, top 0 rejected")
	await _tap("primary")
	_check(_row() == 1, "sheet comes back on the iOS row")
	await _tap("stride_south")
	await _tap("primary")
	await _board("web", "Web: focused page kept, unfocused page rejected")
	await _tap("primary")
	_say("Unknown kind \"desktop\": take_example says no, the sheet stays put")
	var rules = Rules.new()
	_check(not rules.take_example("desktop"), "take_example rejects desktop")
	_check(Rules.picked == "web", "rejected pick keeps the last good kind")
	await _hold(1.8)
	_check(_scene_is(OPENER), "still on the sheet")
	# Force the board with a bad kind to show its own guard.
	Rules.picked = "desktop"
	get_tree().change_scene_to_file(BOARD)
	_say("The board refuses it too: Unknown example")
	await _hold(0.5)
	_check(_text("Caption") == "Unknown example", "board guards an unknown kind")
	await _hold(1.8)
	print("demo_driver done: misses=%d" % misses)
	get_tree().quit(misses)

func _board(kind: String, line: String) -> void:
	_say(line + "  (F goes back)")
	await _hold(0.4)
	_check(_scene_is(BOARD), "board open for " + kind)
	_check(_text("Caption") == kind, kind + " caption")
	_check(_text("PassLine") == "kept", kind + " pass line kept")
	_check(_text("RejectLine") == "rejected", kind + " reject line rejected")
	await _hold(2.2)

func _tap(action: String) -> void:
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	await _hold(0.15)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await _hold(0.3)

func _click(at: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = at
	down.global_position = at
	down.pressed = true
	down.set_meta("demo", true)
	Input.parse_input_event(down)
	await _hold(0.15)
	var up: InputEventMouseButton = down.duplicate()
	up.pressed = false
	up.set_meta("demo", true)
	Input.parse_input_event(up)
	await _hold(0.3)

func _hold(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _say(text: String) -> void:
	note.text = text

func _row() -> int:
	var sheet: Node = get_tree().current_scene
	return int(sheet.get("index")) if sheet != null else -1

func _scene_is(path: String) -> bool:
	var scene: Node = get_tree().current_scene
	return scene != null and scene.scene_file_path == path

func _text(node_name: String) -> String:
	var scene: Node = get_tree().current_scene
	if scene == null or not scene.has_node(node_name):
		return ""
	return (scene.get_node(node_name) as Label).text

func _check(ok: bool, what: String) -> void:
	if not ok:
		misses += 1
	print("%s: %s" % ["PASS" if ok else "FAIL", what])
