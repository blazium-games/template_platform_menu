extends CanvasLayer

# "Paused / Esc to resume" veil. BootGuard pauses the tree on halt;
# this layer keeps processing and shows while the tree is paused.

const Look = preload("res://scripts/look.gd")

var shade: ColorRect

func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	shade = ColorRect.new()
	shade.color = Color(Look.BASE, 0.82)
	shade.size = Vector2(1280, 720)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_line("Paused", Look.TITLE_FONT, 96, Look.INK, 270)
	_line("Esc to resume", Look.BODY_FONT, 32, Look.DIM, 380)
	shade.visible = false

func _line(text: String, font: Font, size: int, colour: Color, y: float) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, y)
	label.size = Vector2(1280, size + 8)
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	shade.add_child(label)

func _process(_delta: float) -> void:
	shade.visible = get_tree().paused
