class_name RangeHud
extends CanvasLayer
## n36 shooting range (dev only): the range's screen text. Top left, an ink plate with the weapon
## in Rivet's hand and the readout of the dummy hit last (large, so it reads while fighting);
## bottom left, the keys. The per-dummy plates are RangeLabels (a child, under this plate).

const ENGLISH: Translation = preload("res://data/loc/en.po")
const PLATE: Color = Color(0.090, 0.075, 0.106, 0.88)

var session: GauntletSession
var dummies: RangeDummies
var labels: RangeLabels = RangeLabels.new()
var _weapon: Label
var _latest: Label
var _hint: Label


func _ready() -> void:
	TranslationServer.add_translation(ENGLISH)
	name = &"RangeHud"
	layer = RenderLayers.canvas(&"hud")
	labels.dummies = dummies
	add_child(labels)
	var plate: PanelContainer = PanelContainer.new()
	plate.add_theme_stylebox_override(&"panel", TestMenuStyle.plate(PLATE))
	plate.position = Vector2(18, 18)
	plate.custom_minimum_size = Vector2(330, 0)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)
	var column: VBoxContainer = VBoxContainer.new()
	plate.add_child(column)
	column.add_child(TestMenuStyle.label(tr(&"MENU__MODE_RANGE"), 15, Color(Ink.CREAM, 0.7)))
	_weapon = TestMenuStyle.label("", 22, Ink.CREAM)
	column.add_child(_weapon)
	_latest = TestMenuStyle.label("", 18, Ink.CREAM)
	column.add_child(_latest)
	_hint = TestMenuStyle.label(tr(&"RANGE__KEYS"), 15, Ink.CREAM)
	_hint.add_theme_color_override(&"font_outline_color", Ink.INK)
	_hint.add_theme_constant_override(&"outline_size", 6)
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_hint.position = Vector2(20, -40)
	add_child(_hint)


func _process(_delta: float) -> void:
	if session == null or session.stage == null:
		return
	var held: StringName = session.pilot.wheel.selected() if session.pilot.wheel != null else &""
	_weapon.text = tr(&"RANGE__WEAPON").format({"weapon": weapon_name(held)})
	var post: RangePost = dummies.latest()
	_latest.text = "\n".join(RangeRead.lines(post)) if post != null else tr(&"RANGE__NO_HIT")
	_hint.position.y = get_viewport().get_visible_rect().size.y - 40.0


## A weapon id as words ("plasma_sword" -> "plasma sword"; hands = the claw).
static func weapon_name(id: StringName) -> String:
	if id == &"" or id == RivetWheel.HANDS:
		return String(MeleeTable.CLAW).replace("_", " ")
	return String(id).replace("_", " ").replace("-", " ")
