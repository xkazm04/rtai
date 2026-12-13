class_name SoulPerfect
extends RefCounted
## n39 ghosts: the lane's ONE question, "was this tick a perfect defence, and of which kind?".
## SoulAnswer.step asks it in one line (kind); the night's single definition of a perfect parry
## or dodge (the rivet lane) replaces that line, and this file goes with it.
## Until then: a perfect parry is a round deflected or a blow blocked inside the first
## window_ticks of a guard raised after rearm_ticks down (never a held, mashed or just-broken
## guard), or, under --stance, a blow the stance's own timed parry turned (a pouncer's leap, a
## winch's hook, a lobber's canister batted back); a perfect dodge is a hostile round or a
## landing blow crossing Rivet inside the roll's invulnerable ticks, once per roll.

const PARRY: StringName = &"parry"
const DODGE: StringName = &"dodge"

var tuning: SoulsN39 = SoulsN39.shipped()
## The body whose round or blow the dodge slipped (0 = unknown: a parry).
var from_id: int = 0
var _was_up: bool = false
var _down: int = 1000
var _fresh: int = 0
var _blocks: int = 0
var _turned: int = -1
var _roll_paid: bool = false
## The guard broke since it was last raised: its next raise is not a parry.
var _spoiled: bool = false


## PARRY, DODGE or "" for the tick about to be stepped. Call once per tick. The stage is the
## deploy's (TonnageDump.stage_now, set by GhostPilot.drive just before).
func kind(ghosts: GhostPilot) -> StringName:
	var arena: CombatArena = ghosts.deploy.dump.stage_now.arena
	from_id = 0
	var timed: bool = parried(ghosts.deploy.dump.stage_now.pilot.guard)
	if turned(arena) or timed:
		return PARRY
	if dodged(arena, ghosts.deploy.dump.stage_now.pilot.motion.invulnerable()):
		return DODGE
	return &""


## True on the tick a block or deflect is seen that landed inside a fresh raise's window.
func parried(guard: PlayerGuard) -> bool:
	if guard == null:
		return false
	var up: bool = guard.up()
	var blocks: int = guard.deflects + guard.melee_blocks
	var perfect: bool = blocks > _blocks and _fresh > 0
	_blocks = blocks
	_fresh = 0 if perfect or not up else maxi(0, _fresh - 1)
	_spoiled = _spoiled or guard.broken()
	if up and not _was_up:
		if _down >= tuning.answer_rearm_ticks and not _spoiled:
			_fresh = tuning.answer_window_ticks
		_spoiled = false
	_down = 0 if up else mini(_down + 1, 1000)
	_was_up = up
	return perfect


## True on the tick after the stance's timed parry (--stance) turned a street blow.
func turned(arena: CombatArena) -> bool:
	if not DuelParry.on(arena):
		return false
	var count: int = arena.duel.stance.tally.parries
	var rose: bool = _turned >= 0 and count > _turned
	_turned = count
	return rose


## True once per roll when a hostile round or a landing blow crosses Rivet's invulnerable body.
func dodged(arena: CombatArena, invulnerable: bool) -> bool:
	if not invulnerable:
		_roll_paid = false
		return false
	if _roll_paid:
		return false
	var r: Fighter = arena.rivet
	for s: Shot in arena.shots:
		if s.from_rivet:
			continue
		var before: Vector2 = s.pos - s.vel * SimClock.TICK_DT
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(r.pos, before, s.pos)
		if near.distance_to(r.pos) <= r.radius_m + tuning.answer_graze_m:
			from_id = s.shooter_id
			_roll_paid = true
			return true
	for h: Fighter in arena.hostiles:
		var close: bool = h.pos.distance_to(r.pos) <= tuning.answer_blow_m
		if h.alive() and h.swing_left == 1 and close:
			from_id = h.id
			_roll_paid = true
			return true
	return false


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_fresh)
	out.put_32(_down)
	out.put_32(_turned)
	out.put_8(int(_roll_paid) | (int(_spoiled) << 1))
