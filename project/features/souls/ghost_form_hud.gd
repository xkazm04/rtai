class_name GhostFormHud
extends Control
## Bottom-left soul strip with a number on each chip and a teal rim on the current form.

## Once a synced frame, when everything of that frame is in.
signal synced

const PAPER: Color = Color("e9dcc3")
const INK: Color = Color("17131b")
const TEAL: Color = Color(0.18, 0.77, 0.71)
const CHIP_R: float = 26.0
const GAP: float = 58.0
const MARGIN: float = 18.0
const TEXT_SIZE: int = 18
const RIM_PX: float = 2.0
const CURRENT_RIM_PX: float = 2.5
const COOL_DIM: Color = Color(0.42, 0.42, 0.47, 1.0)
const LOCKED_INK: Color = Color(INK, 0.82)
const TEXT_OUTLINE_PX: int = 5
const COOL_ARC_K: float = 1.12
const COOL_ARC_PX: float = 4.0

var order: Array[StringName] = []
var names: Dictionary[StringName, String] = {}
var current: StringName = &"base"
var selected: StringName = &""
## 0..1 cooldown left per form (1 = just started cooling).
var cooling: Dictionary[StringName, float] = {}
var locked: Dictionary[StringName, bool] = {}
var madness_k: float = 0.0
var cost_k: float = 0.0
var morph_k: float = 1.0
var number_hints: Dictionary[StringName, String] = {}
var key_hint: String
## true while a story line is up (StoryForms: quest 1's subtitle box takes the bottom centre): the
## strip folds to the one avatar that matters, the current form (in base the selected ghost).
var compact: bool = false
## n31 ghost 26: a refused press shakes its chip under a fading amber rim.
var cue: GhostRefusalCue = GhostRefusalCue.new()
var layout: GhostFormLayout = GhostFormLayout.for_device(DeviceProfile.shared())
var plate: StyleBoxFlat = StyleBoxFlat.new()
var _named: StringName = &""
var _cursor: WeaponCursor = WeaponCursor.new()
## n45: the plate, the avatars, their arcs and the bar, each drawn again only when it changes; and
## what the texts on screen were drawn from.
var _strip: GhostFormStrip
var _shown: Array = []


func _init() -> void:
	_strip = GhostFormStrip.new(self)


func _ready() -> void:
	add_to_group(&"soul_strip")  # n45: a boss fight finds it (BossSoulsClear)
	if layout.gap == GAP:
		layout.gap = 72.0
		layout.all_names = true
	plate.bg_color = Color(INK, 0.55)
	plate.set_corner_radius_all(8)


## Fills the plain values from the state machine (once per frame); the cursor follows `weapon`.
func sync(g: GhostForms, weapon: StringName = &"", pilot: GhostPilot = null) -> void:
	order.assign(g.table.deploy_slots)
	current = g.current() if g.settled() else g.to_id
	selected = g.selected
	key_hint = GhostHudHints.binding(&"ghost_deploy") if current == GhostForms.BASE else ""
	morph_k = g.k()
	madness_k = g.powers.madness / maxf(1.0, g.powers.table.madness_max)
	for id: StringName in order:
		number_hints[id] = GhostNumberKeys.hint(g.table, id)
		var p: PowerDef = g.powers.table.row(g.table.form(id).power)
		var total: float = float(maxi(1, p.cooldown_ticks)) if p != null else 1.0
		cooling[id] = float(g.powers.cooldown_left(g.table.form(id).power)) / total
		if pilot != null and not pilot.transform_unlocked and current == GhostForms.BASE:
			var deploy_row: GhostAttacks.DeployRow = pilot.deploy.strike.attacks.deploy.get(id)
			if deploy_row != null:
				var left: int = pilot.deploy.cooldowns.get(id, 0)
				cooling[id] = float(left) / maxi(1, deploy_row.cooldown_ticks)
		locked[id] = not g.locks.allows(g.table, id)
	var sel: GhostFormDef = g.table.form(selected)
	var row: PowerDef = g.powers.table.row(sel.power) if sel != null else null
	cost_k = row.madness_cost / g.powers.table.madness_max if row != null else 0.0
	cue.sync(pilot.deploy if pilot != null else null)
	_cursor.show_for(weapon, current)
	_look.call_deferred()  # where queue_redraw's own draw would come: all of the frame is in


## Asks for a new drawing of whatever is not as it was last drawn.
func _look() -> void:
	if not is_inside_tree():
		return
	var place: Array = _place()
	_strip.look(place)
	var now: Array = place + [selected, key_hint, PadGlyphArt.active()]
	for id: StringName in shown_chips():
		now.append_array([id, names.get(id, ""), number_hints.get(id, ""), locked.get(id, false)])
	if now != _shown:
		_shown = now
		queue_redraw()
	synced.emit()


## What moves or sizes every chip.
func _place() -> Array:
	return [
		get_viewport_rect().size.y,
		layout.get_instance_id(),
		layout.gap,
		layout.all_names,
		current,
		morph_k,
		cue.form,
		cue.frame,
		cue.cooldown
	]


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_EXIT_TREE:
		_cursor.clear()  # the menus keep the system arrow


## The texts; the rest is the strip's (GhostFormStrip).
func _draw() -> void:
	var shown: Array[StringName] = shown_chips()
	var view_h: float = get_viewport_rect().size.y
	_named = named_chip(shown)
	for i: int in shown.size():
		if not locked.get(shown[i], false):
			_chip_text(shown[i], chip_at(i))
		var label: String = number_hints.get(shown[i], "")
		_number(GhostChipNumber.anchor(layout, view_h, i, label), label)


## The strip's upper left corner.
func corner() -> Vector2:
	var h: float = get_viewport_rect().size.y
	return Vector2(layout.margin, h - layout.margin - layout.card_h)


## Avatar `i`'s centre, shaken by a refusal.
func chip_at(i: int) -> Vector2:
	return layout.chip_center(get_viewport_rect().size.y, i) + cue.offset(shown_chips()[i])


func chip_r(id: StringName) -> float:
	if id != current:
		return layout.chip_r
	var r: float = layout.chip_r * 1.18
	return r * (1.0 + 0.12 * sin(morph_k * PI)) if morph_k < 1.0 else r


## The avatars the strip draws: every ghost, or folded (compact) the current form or the selected.
func shown_chips() -> Array[StringName]:
	if not compact or order.is_empty():
		return order
	if current != GhostForms.BASE:
		return [current]
	return [selected if order.has(selected) else order[0]]


## The avatar that carries its name when the layout names one: the selected ghost, else the first.
func named_chip(shown: Array[StringName]) -> StringName:
	if shown.is_empty():
		return &""
	return selected if shown.has(selected) else shown[0]


func _chip_text(id: StringName, c: Vector2) -> void:
	if layout.all_names or id == _named:
		_name(id, c, ThemeDB.fallback_font)
	if id == selected and key_hint != "":
		GhostHudHints.label(self, c + Vector2(0.0, chip_r(id) + 8.0), key_hint)


## The ghost's name above its avatar, ink on a paper outline (the grown avatar clips none).
func _name(id: StringName, c: Vector2, font: Font) -> void:
	var label: String = names.get(id, String(id))
	var ts: int = layout.text_size
	var tw: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x
	_text(font, c + Vector2(-tw * 0.5, -layout.chip_r * 1.18 - 6.0), label)


## The chip's key number: large paper digit on an ink plate (GhostChipNumber).
func _number(at: Vector2, label: String) -> void:
	GhostChipNumber.draw(self, at, label, layout.number_size)


## Ink on a paper outline: reads on bright ground by the ink and on dark ground by the paper.
func _text(font: Font, at: Vector2, label: String) -> void:
	var ts: int = layout.text_size
	var s: int = TEXT_OUTLINE_PX
	draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, ts, s, PAPER)
	draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, ts, INK)
