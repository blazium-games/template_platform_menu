extends Node2D

const Rules = preload("res://scripts/rules.gd")
const Look = preload("res://scripts/look.gd")
var rules = Rules.new()

func _ready() -> void:
	var lens: Camera2D = get_node("SheetLens")
	lens.make_current()
	var kind: String = Rules.picked
	var caption: Label = get_node("Caption")
	var kept: Label = get_node("PassLine")
	var denied: Label = get_node("RejectLine")
	(get_node("Icon") as Node2D).set("kind", kind)
	if not rules.example_ok(kind):
		_refuse(caption)
		kept.text = ""
		denied.text = ""
		return
	caption.text = kind
	(get_node("RuleLine") as Label).text = "Rule: " + Look.rule_line(kind)
	kept.text = "kept" if rules.pass_line(kind) else "missing"
	denied.text = "rejected" if not rules.reject_line(kind) else "missing"
	_stage(kind)

# Same values the rules run: the passing one on the left, the rejecting one on the right.
func _stage(kind: String) -> void:
	var good: Node2D = get_node("KeptMock")
	var bad: Node2D = get_node("DeniedMock")
	var good_top := 62.0 if kind == "ios" else 48.0
	good.show_rule(kind, good_top, true, rules.pass_line(kind))
	bad.show_rule(kind, 0.0, false, rules.reject_line(kind))
	_enter(good, 0.0)
	_enter(bad, 0.12)
	_verdict(good, get_node("PassLine"), 0.45, "confirm")
	_verdict(bad, get_node("RejectLine"), 0.95, "reject")

func _enter(mock: Node2D, delay: float) -> void:
	var home := mock.position.y
	mock.position.y = home + 40.0
	mock.modulate.a = 0.0
	var slide := create_tween().set_parallel()
	slide.tween_property(mock, "position:y", home, 0.3).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	slide.tween_property(mock, "modulate:a", 1.0, 0.25).set_delay(delay)

# Pops the badge and the verdict line in, with a sound; a reject also shakes.
func _verdict(mock: Node2D, line: Label, delay: float, sound: String) -> void:
	line.modulate.a = 0.0
	var pop := create_tween()
	pop.tween_interval(delay)
	pop.tween_callback(Look.play.bind(self, sound))
	pop.tween_property(mock, "stamp", 1.0, 0.22).from(0.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.parallel().tween_property(line, "modulate:a", 1.0, 0.2)
	if sound == "reject":
		var x := mock.position.x
		for i in 4:
			pop.tween_property(mock, "position:x", x + (10.0 if i % 2 == 0 else -10.0), 0.04)
		pop.tween_property(mock, "position:x", x, 0.04)

func _refuse(caption: Label) -> void:
	caption.text = "Unknown example"
	caption.add_theme_color_override("font_color", Look.DENIED)
	(get_node("Icon") as Node2D).set("tint", Look.DENIED)
	(get_node("RuleLine") as Label).text = "Only android, ios, and web have a rule. Nothing runs."
	(get_node("KeptMock") as Node2D).visible = false
	(get_node("DeniedMock") as Node2D).visible = false
	Look.play(self, "reject")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("primary"):
		Look.play(self, "back")
		get_tree().change_scene_to_file("res://scenes/opener.tscn")
