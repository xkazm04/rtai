extends GutTest
## n45 whole-body: no half is joined at a point nobody measured, and the mended cells stay off with
## the switch off.

const ON: String = "--whole-body-n45=on"
const P55_BLOWS: String = RivetStrips.DIR + "p55/rivet_blows.png"
const P55_RUN: String = RivetStrips.DIR + "p55/rivet_run8.png"
## Claw's own sheets: nothing of an upper half hangs further under the collar (110-space units).
const CLAW: PackedStringArray = ["rivet_blows", "rivet_strike", "rivet_beat", "rivet_grab"]
const DEEPEST: float = 65.0
const RES: float = 1.5
## The raised claws whose collar the tool's band missed: eight cells, both pitches.
const RAISED: PackedStringArray = [
	"p55/rivet_blows 10",
	"p55/rivet_blows 11",
	"p55/rivet_blows 12",
	"p55/rivet_blows 13",
	"p55/rivet_blows 14",
	"p70/rivet_blows 10",
	"p70/rivet_blows 11",
	"p70/rivet_blows 13",
]


func before_each() -> void:
	LaunchArgs.parse(PackedStringArray([ON]))


func after_each() -> void:
	LaunchArgs.parse()


## Every row of the table, as [half, sheet, frame].
func _cells() -> Array[Array]:
	var t: DataTable = DataTable.open(RivetHips.TABLE, RivetHips.SCHEMA)
	var out: Array[Array] = []
	for half: String in [RivetHips.LEGS, RivetHips.UPPER]:
		var sheets: Dictionary = t.object(t.raw, half)
		for sheet: String in sheets:
			for key: String in t.object(t.object(sheets, sheet), "cells"):
				out.append([half, sheet, key.to_int()])
	return out


func _cut(half: String, sheet: String, frame: int) -> RivetHips.Cut:
	return RivetHips.cut(half, RivetStrips.DIR + sheet + ".png", frame)


## The claw cells that hang too far under their join point: the point is not on the collar.
func _hanging() -> PackedStringArray:
	var out: PackedStringArray = []
	for c: Array in _cells():
		var sheet: String = c[1]
		if str(c[0]) != RivetHips.UPPER or not sheet.get_file() in CLAW:
			continue
		var half: String = c[0]
		var frame: int = c[2]
		var cut: RivetHips.Cut = _cut(half, sheet, frame)
		var low: float = 0.0
		for p: Vector2 in cut.points:
			low = maxf(low, p.y)
		var size: float = RivetHips.size(RivetStrips.DIR + sheet + ".png", frame)
		if (low - cut.at.y) / (RES * size) > DEEPEST:
			@warning_ignore("return_value_discarded")
			out.append("%s %d" % [sheet, frame])
	out.sort()
	return out


func test_every_cell_has_a_measured_point() -> void:
	var cells: Array[Array] = _cells()
	assert_gt(cells.size(), 600, "the whole table")
	for c: Array in cells:
		var half: String = c[0]
		var sheet: String = c[1]
		var frame: int = c[2]
		var cut: RivetHips.Cut = _cut(half, sheet, frame)
		assert_true(cut != null and cut.measured(), "%s %s %d" % c)


func test_every_claw_half_joins_at_its_collar() -> void:
	assert_eq(_hanging(), PackedStringArray(), "mended")
	LaunchArgs.parse()
	assert_eq(_hanging(), RAISED, "off: the eight as shipped, and the measure sees them")


func test_switched_off_is_as_shipped() -> void:
	var cut: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, P55_BLOWS, 10)
	assert_eq(cut.at, Vector2(128, 135))
	var mended: int = RivetHips.cut(RivetHips.LEGS, P55_RUN, 18).points.size()
	LaunchArgs.parse()
	assert_eq(cut.at, Vector2.ZERO, "the point the game has used")
	var plain: int = RivetHips.cut(RivetHips.LEGS, P55_RUN, 18).points.size()
	assert_gt(mended, plain, "the hips come with the switch only")


func test_a_cell_nobody_measured_is_drawn_whole() -> void:
	var cut: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, P55_BLOWS, 0)
	var was: Vector2 = cut.true_at
	cut.true_at = Vector2.ZERO
	assert_null(RivetHips.cut(RivetHips.UPPER, P55_BLOWS, 0), "no join at a point nobody measured")
	cut.true_at = was
