class_name BladeMarks
extends RefCounted
## n31-melee 04b: one weapon's hit mark beside the claw's rakes (melee_marks.json `katana`,
## `plasma_sword`, `chainsaw`; drawn by ClawMarks, view only, never read by the sim). Styles:
## `cut` one thin straight line along the swing's tangent, ink edged with a cream highlight, and on
## a human a short red bead line welling up along it; `sear` the same line burnt in ember
## (an opaque ember core and rim on the ink line, the core thinning away to the dark char);
## `bite` the saw's kerf at the contact, a jagged ink stroke with a chattering cream starburst
## (SawMarks.burst) held on the victim while the grind holds. Full length on the hit frame (the
## hit-stop holds it).

const BEADS: int = 5
const TEETH: int = 7
## The bite sits this far from the victim's centre toward Rivet (the near side of the body).
const BITE_M: float = 0.2
## The teeth chatter for this share of the bite's life (the grind); the kerf fades over the rest.
const GRIND_FRAC: float = 0.6
## n34 react 03y-b: the chattering burst draws this share of burst_m (0.84 m across read as a
## floating star). `--chain-bite=off` = full.
const BITE_BURST_K: float = 0.6
## The sear's ember core holds full width to this share of its life, then thins to 0 by SEAR_COOL_T.
const SEAR_HOT_T: float = 0.5
const SEAR_COOL_T: float = 0.9
## The opaque ember rim round the sear's ink line (px each side) for its first SEAR_RIM_T.
const SEAR_RIM_PX: float = 2.0
const SEAR_RIM_T: float = 0.25

var style: StringName = &""
var flash_ticks: int = 0
var cut_m: float = 0.0
var edge_px: float = 0.0
var core_px: float = 0.0
var blood_m: float = 0.0
var burst_m: float = 0.0
var tilt: float = 0.0


static func from_row(t: DataTable, row: Dictionary) -> BladeMarks:
	var b: BladeMarks = BladeMarks.new()
	b.style = StringName(t.text(row, "style"))
	b.flash_ticks = t.integer(row, "flash_ticks")
	b.cut_m = t.num(row, "cut_m")
	b.edge_px = t.num(row, "edge_px")
	b.core_px = t.num(row, "core_px")
	b.blood_m = t.num(row, "blood_m")
	b.burst_m = t.num(row, "burst_m")
	b.tilt = deg_to_rad(t.num(row, "tilt_deg"))
	return b


## The mark at `at` (metres) for a blow along `blow`, `age` ticks after the hit.
func draw(ci: CanvasItem, at: Vector2, blow: float, age: int, human: bool) -> void:
	draw_to(DrawSink.of(ci), at, blow, age, human)


## draw() on any sink (a test's DrawRecorder reads the calls).
func draw_to(ci: DrawSink, at: Vector2, blow: float, age: int, human: bool) -> void:
	var t: float = float(age) / float(maxi(flash_ticks, 1))
	var across: Vector2 = Vector2.from_angle(blow + PI * 0.5 + tilt)
	var p0: Vector2 = Ink.px(at - across * cut_m * 0.5)
	var p1: Vector2 = Ink.px(at + across * cut_m * 0.5)
	match style:
		&"cut":
			_cut(ci, p0, p1, t)
			if human and blood_m > 0.0:
				_beads(ci, at, blow, across, t)
		&"sear":
			_sear(ci, p0, p1, t)
		&"bite":
			_bite(ci, at, blow, across, age)


func _cut(ci: DrawSink, p0: Vector2, p1: Vector2, t: float) -> void:
	var a: float = 1.0 - t * t
	var w: float = 1.0 - 0.4 * t
	ci.line(p0, p1, Color(Ink.INK, a), edge_px * w, true)
	ci.line(p0, p1, Color(Ink.CREAM, a), core_px * w, true)


## Red beads along the cut, a hair below it along the blow, welling up over the first third.
func _beads(ci: DrawSink, at: Vector2, blow: float, across: Vector2, t: float) -> void:
	var grow: float = minf(t * 3.0, 1.0)
	var a: float = 1.0 - t * t * t
	var below: Vector2 = Vector2.from_angle(blow) * 0.03
	for i: int in BEADS:
		var k: float = (float(i) / float(BEADS - 1) - 0.5) * blood_m
		var p: Vector2 = Ink.px(at + below + across * k)
		var r: float = (1.2 + 1.3 * grow) * (0.7 + 0.3 * float((i * 7) % 3))
		ci.circle(p, r, Color(KillMarkArt.BLOOD, a))


## The plasma cut, drawn for the FX print (look_d4_item: a pixel under alpha 0.75 prints as a flat
## ink tint and an opaque one snaps to its nearest ink, so an ember-to-char or cream-to-ember blend
## snaps to vermilion or cream): unblended strokes only. While hot an opaque ember rim round the ink
## line and an opaque ember core; cooling, the core thins to nothing and the ink fades as the char.
func _sear(ci: DrawSink, p0: Vector2, p1: Vector2, t: float) -> void:
	var core_k: float = sear_core_k(t)
	if t < SEAR_RIM_T:
		ci.line(p0, p1, KillHoleFx.EMBER, edge_px + SEAR_RIM_PX * 2.0, true)
	ci.line(p0, p1, Color(PlasmaScorchView.CHAR, 1.0 - t * t * t), edge_px, true)
	if core_k > 0.0:
		ci.line(p0, p1, KillHoleFx.EMBER, maxf(core_px * core_k, 1.0), true)


## n31 04d: a through-the-slab blow's flick off the shield's face at `at` (m), the blow along
## `blow`, `t` of its life: the baton's amber arc (a zig-zag jumping back toward Rivet) or the
## plasma sword's ember spit (short strokes fanned back). Opaque ink under opaque ember (the FX
## print keeps amber), thinning rather than fading (a translucent stroke prints as ink).
static func slab(ci: CanvasItem, at: Vector2, blow: float, t: float, arc: bool) -> void:
	slab_to(DrawSink.of(ci), at, blow, t, arc)


## slab() on any sink.
static func slab_to(ci: DrawSink, at: Vector2, blow: float, t: float, arc: bool) -> void:
	var back: Vector2 = Vector2.from_angle(blow + PI)
	var w: float = 1.0 - 0.6 * t
	var reach: float = 0.3 + 0.4 * t
	if arc:
		var pts: PackedVector2Array = PackedVector2Array()
		for i: int in 6:
			var k: float = float(i) / 5.0
			var side: float = 0.1 * (1.0 if (i + int(t * 9.0)) % 2 == 0 else -1.0) * k
			@warning_ignore("return_value_discarded")
			pts.push_back(Ink.px(at + back * reach * k + back.orthogonal() * side))
		ci.polyline(pts, Ink.INK, 6.0 * w, true)
		ci.polyline(pts, KillHoleFx.EMBER, 3.0 * w, true)
		return
	for i: int in 4:
		var d: Vector2 = back.rotated(deg_to_rad(-45.0 + 30.0 * float(i)))
		var p0: Vector2 = Ink.px(at + d * reach * 0.45)
		var p1: Vector2 = Ink.px(at + d * reach)
		ci.line(p0, p1, Ink.INK, 6.0 * w, true)
		ci.line(p0, p1, KillHoleFx.EMBER, 3.0 * w, true)


## The sear's ember core width (share of core_px) at life share `t`: full while hot, thinning to 0.
static func sear_core_k(t: float) -> float:
	return clampf((SEAR_COOL_T - t) / (SEAR_COOL_T - SEAR_HOT_T), 0.0, 1.0)


## The saw's bite: a jagged kerf across the contact and a chattering burst on the teeth.
func _bite(ci: DrawSink, at: Vector2, blow: float, across: Vector2, age: int) -> void:
	var along: Vector2 = Vector2.from_angle(blow)
	var bite: Vector2 = at - along * BITE_M
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in TEETH:
		var k: float = float(i) / float(TEETH - 1) - 0.5
		var jag: float = 0.04 * (1.0 if (i + age / 3) % 2 == 0 else -1.0)
		@warning_ignore("return_value_discarded")
		pts.push_back(Ink.px(bite + across * k * cut_m + along * jag))
	var a: float = 1.0 - 0.6 * float(age) / float(maxi(flash_ticks, 1))
	ci.polyline(pts, Color(Ink.INK, a), edge_px, true)
	ci.polyline(pts, Color(Ink.CREAM, a), core_px, true)
	if age > int(float(flash_ticks) * GRIND_FRAC):
		return
	var chatter: float = float(age % 4) / 4.0
	var k: float = BITE_BURST_K if MeleeWound.saw_stagger() else 1.0
	var r: float = burst_m * k * Ink.PX_PER_M * (0.8 + 0.2 * chatter)
	var centre: Vector2 = Ink.px(bite)
	var turn: float = float(age) * 0.9
	var spread: float = 0.3 * chatter
	ci.custom(
		&"burst",
		[centre, r, turn, spread],
		func(c: CanvasItem) -> void: SawMarks.burst(c, centre, r, turn, spread)
	)
