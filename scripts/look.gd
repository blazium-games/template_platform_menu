extends RefCounted

# Shared Hub colours, fonts, and UI sounds for the sheet and the board.
# Fonts are CC0 pixel fonts (m5x7, monogram); sounds are trimmed CC0 UI tones.

const BASE := Color("231c37")
const PANEL := Color("2e2547")
const PANEL_HI := Color("3d2d60")
const ACCENT := Color("ad41de")
const INK := Color("efe9f7")
const DIM := Color("9a8db8")
const KEPT := Color("4fd18b")
const DENIED := Color("ff5d73")
const BODY_FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const TITLE_FONT := preload("res://assets/font_monogram/monogram.ttf")
const SOUNDS := {
	"move": preload("res://assets/obsydianx_interface_sfx/cursor_style_2.ogg"),
	"confirm": preload("res://assets/obsydianx_interface_sfx/confirm_style_2_001.ogg"),
	"reject": preload("res://assets/obsydianx_interface_sfx/error_style_2_001.ogg"),
	"back": preload("res://assets/obsydianx_interface_sfx/back_style_1_001.ogg"),
}
const QUIET_DB := -12.0

# The rule each platform runs, as one short line for rows and boards.
static func rule_line(kind: String) -> String:
	if kind == "android":
		return "status bar top >= 48"
	if kind == "ios":
		return "notch top >= 62"
	if kind == "web":
		return "page must have focus"
	return "no rule for this kind"

# Plays a sound on the root so it survives a scene change.
static func play(from: Node, sound: String) -> void:
	if from == null or not from.is_inside_tree() or not SOUNDS.has(sound):
		return
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[sound]
	player.volume_db = QUIET_DB
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	from.get_tree().root.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

# A rounded box drawn with a StyleBoxFlat; border 0 means filled only.
static func box(fill: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.corner_detail = 6
	style.anti_aliasing = false
	return style
