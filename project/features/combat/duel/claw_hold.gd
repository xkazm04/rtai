class_name ClawHold
extends RefCounted
## n43 claw (--claw-n43): Rivet's side of a finisher that takes hold. The blow's tick seizes the
## victim, then he is hoisted, swung over the dome and thrown. A picture only: the kill, the swing
## and Rivet's legs are the sim's, so any new swing, roll or shot lets go at once. ArenaRigs' Rivet
## rig carries it (META); FinaleHold moves the body to the claw.

const META: StringName = &"claw_hold"
## Ages (arena ticks from the blow) at which each pose begins, and how long the throw's pose stays.
const HOIST_AT: int = 4
const OVER_AT: int = 11
const THROW_AT: int = 16
const HURL_TICKS: int = 8

var arena: CombatArena
var melee: PlayerMelee
var at_tick: int
## n44: the throw the simulation runs: when he lets go and where to. null = the picture's own.
var thrown: ClawThrow = null
var released: int = -1
var _starts: int
var _done: bool = false  # dropped or thrown out: a hold never comes back
var _seize: Vector2
var _throw: Vector2


static func begin(
	rig: CutRig, p_arena: CombatArena, p_melee: PlayerMelee, line: Vector2
) -> ClawHold:
	var h: ClawHold = ClawHold.new()
	h.arena = p_arena
	h.melee = p_melee
	h.at_tick = p_arena.tick
	h._starts = p_melee.starts
	h._seize = p_arena.rivet.facing
	h._throw = line
	rig.set_meta(META, h)
	return h


static func of(rig: CutRig) -> ClawHold:
	if not rig.has_meta(META):
		return null
	var h: ClawHold = rig.get_meta(META)
	return h


func age() -> int:
	return arena.tick - at_tick


## True while the drawn figure is the hold's. Lets go when its time is up or he does something else.
func shown(rig: CutRig) -> bool:
	if thrown != null:
		return _shown_as_thrown(rig)
	var busy: bool = rig.dead or rig.clips.rolling() or melee.starts != _starts
	busy = (
		busy
		or rig.clips.hit_t > 0.0
		or (age() > HOIST_AT and rig.get_meta(RivetFrames.FIRE, false) == true)
	)
	if released < 0 and (busy or age() >= THROW_AT):
		released = age()
	# The blow's own clip may outlast the throw by a tick: its slam must not show again.
	var still: bool = rig.clips.strike_t >= 0.0
	_done = _done or busy
	if released >= 0 and age() - released >= HURL_TICKS and not still:
		_done = true
	return not _done


func _shown_as_thrown(rig: CutRig) -> bool:
	released = thrown.released
	_done = _done or rig.dead or (thrown.cut and age() > 0)
	if released >= 0 and age() - released >= HURL_TICKS and rig.clips.strike_t < 0.0:
		_done = true
	return not _done


func row() -> int:
	if released >= 0:
		return RivetClawSheet.Grab.HURL
	if age() < HOIST_AT:
		return RivetClawSheet.Grab.SEIZE
	return RivetClawSheet.Grab.HOIST if age() < OVER_AT else RivetClawSheet.Grab.OVERHEAD


## The facing he holds: where he seized, then where he throws.
func octant() -> int:
	var line: Vector2 = _seize if released < 0 and age() < OVER_AT else _throw
	if thrown != null and line == _throw:
		line = thrown.line
	return posmod(roundi(line.angle() / (PI * 0.25)), 8)
