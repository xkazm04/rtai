class_name RivetArmedRun
extends RefCounted
## n35 armedrun (owner's n34 pick): a shot fired while Rivet walks or runs keeps his armed
## walk/run grid. Before, every round latched the equipped strip's standing fire cell
## (RivetStrips.fire_latched) for RivetFrames.FIRE_TICKS: his legs froze mid-stride and he glided,
## then snapped back to the grid. Now the grid keeps stepping on the ground walked, and the round
## and its flash leave the muzzle drawn in the current grid frame (data/tables/
## rivet_grid_muzzle.json, tools/art/rivet_grid_muzzle.py), published as HeldMuzzle by
## RivetMuzzle. On a bare stride the separate held gun publishes its own tip. A facing whose gun
## the drawn back hides uses the caller's fallback. Standing still keeps the fire cell.
## View only: no sim. `--armed-run=off` = the latch.

const TABLE: String = "res://data/tables/rivet_grid_muzzle.json"
const SCHEMA: String = "gtai.rivet-grid-muzzle/1"
const NONE: Vector2 = Vector2(-1.0, -1.0)
## n35: on after the bar (docs/decisions.md rivet/armed-run); --armed-run=off is the before.
const DEFAULT: bool = true
static var enabled: bool = DEFAULT
static var _points: Dictionary[String, Dictionary] = {}
static var _loaded: bool = false


## A painted gun uses the measured grid. A separate gun on the moving claw supplies its own tip.
static func keeps(rig: CutRig, path: String, weapon: StringName) -> bool:
	if not enabled or RivetWindup.striking(rig):
		return false
	if path.get_file() in [RivetWalk.RUN, RivetWalk.STRIP, RivetWalk.STRIP4]:
		var hold: HeldTable.Hold = HeldTable.shipped().hold_of(weapon)
		return hold != null and hold.id in [&"sidearm", &"long_gun", &"heavy", &"tube"]
	return _table().has(path)


## The grid row drawn for a figure aiming along octant `o`: while a kept shot is up, the aim's own
## row (the fire cell's facing), not the stride's twist toward the travel: a twisted row drew the
## gun up to 135 deg off the shot (the toward-camera row holds a rifle pointing right while the
## round left down-left). Else RivetStride.row.
static func row(rig: CutRig, o: int) -> int:
	var shot: bool = enabled and RivetWalk.is_armed(rig.head_card) and RivetStrips.fire_latched(rig)
	return o if shot and not RivetWindup.striking(rig) else RivetStride.row(rig, o)


## The drawn muzzle of grid `path`'s frame `frame` in the grid cell's texels (from its top-left),
## NONE when the switch is off, the grid is not measured or the frame hides the gun.
static func point(path: String, frame: int) -> Vector2:
	if not enabled:
		return NONE
	var by_frame: Dictionary = _table().get(path, {})
	return by_frame.get(frame, NONE)


static func _table() -> Dictionary[String, Dictionary]:
	if _loaded:
		return _points
	_loaded = true
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var grids: Dictionary = t.object(t.raw, "grids")
	for art: String in grids:
		var rows: Dictionary = t.object(grids, art)
		for name: String in rows:
			var frames: Dictionary = t.object(t.object(rows, name), "frames")
			var by_frame: Dictionary = {}
			for f: String in frames:
				by_frame[int(f)] = t.vec(frames, f)
			_points[RivetStrips.DIR + art + "/" + name + ".png"] = by_frame
	return _points
