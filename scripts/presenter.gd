extends Node2D

const Rules = preload("res://scripts/rules.gd")
const Look = preload("res://scripts/look.gd")
const ROW_X := 80.0
const ROW_NUDGE := 16.0
var rules = Rules.new()
var index := 0

func kinds() -> PackedStringArray:
	return PackedStringArray(["android", "ios", "web"])

func row_names() -> PackedStringArray:
	return PackedStringArray(["AndroidRow", "IosRow", "WebRow"])

func _ready() -> void:
	var lens: Camera2D = get_node("SheetLens")
	lens.make_current()
	# Start on the row that was opened last, so going back feels continuous.
	var last := kinds().find(Rules.picked)
	if last >= 0:
		index = last
	_paint(false)

func _unhandled_input(event: InputEvent) -> void:
	var list: PackedStringArray = kinds()
	if event is InputEventMouseMotion:
		_hover(event.position)
	elif event.is_action_pressed("stride_south"):
		_select((index + 1) % list.size())
	elif event.is_action_pressed("stride_north"):
		_select((index + list.size() - 1) % list.size())
	elif event.is_action_pressed("primary"):
		# A click on a row picks that row first; anywhere else opens the highlight.
		if event is InputEventMouseButton:
			var hit := _row_at(event.position)
			if hit >= 0:
				index = hit
		_open(list[index])

func _open(kind: String) -> void:
	if rules.take_example(kind):
		Look.play(self, "confirm")
		_go("res://scenes/board.tscn")
		return
	# Unknown kind: stay on the sheet, buzz, and shake the row.
	Look.play(self, "reject")
	var row: Control = get_node(row_names()[index])
	var shake := create_tween()
	for i in 4:
		shake.tween_property(row, "position:x", ROW_X + (8.0 if i % 2 == 0 else -8.0), 0.04)
	shake.tween_property(row, "position:x", ROW_X + ROW_NUDGE, 0.04)

func _hover(at: Vector2) -> void:
	var hit := _row_at(at)
	if hit >= 0 and hit != index:
		_select(hit)

func _row_at(at: Vector2) -> int:
	var names := row_names()
	for i in names.size():
		var row: Control = get_node(names[i])
		var area := Rect2(ROW_X, row.position.y, row.size.x + ROW_NUDGE, row.size.y)
		if area.has_point(at):
			return i
	return -1

func _select(next: int) -> void:
	index = next
	Look.play(self, "move")
	_paint(true)

func _paint(animate := true) -> void:
	var names: PackedStringArray = row_names()
	for i in names.size():
		var row: ColorRect = get_node(names[i]) as ColorRect
		var on := i == index
		row.color = Look.PANEL_HI if on else Look.PANEL
		(row.get_node("Bar") as CanvasItem).visible = on
		(row.get_node("Arrow") as CanvasItem).visible = on
		(row.get_node("Icon") as Node2D).set("tint", Look.ACCENT.lightened(0.3) if on else Look.DIM)
		var target := ROW_X + (ROW_NUDGE if on else 0.0)
		if animate:
			create_tween().tween_property(row, "position:x", target, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		else:
			row.position.x = target
	_preview(animate)

# The right-hand stage shows the highlighted platform with its passing value.
func _preview(animate: bool) -> void:
	var mock: Node2D = get_node("Preview")
	var kind: String = kinds()[index]
	mock.show_rule(kind, 62.0 if kind == "ios" else 48.0, true, true)
	(get_node("StageTitle") as Label).text = Look.rule_line(kind)
	if not animate:
		return
	mock.modulate.a = 0.0
	mock.position.y = 200.0
	var fade := create_tween().set_parallel()
	fade.tween_property(mock, "modulate:a", 1.0, 0.18)
	fade.tween_property(mock, "position:y", 180.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)
