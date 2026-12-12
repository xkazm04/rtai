class_name BossTrack
extends RefCounted
## Preparation follows Rivet, commitment belongs to the player. A planted target is a
## world-space snapshot, independent of later movement of either actor or a script's mark.

const FLAG: String = "--boss-track"

var row: BossTrackRow
var planted: bool = false
var lost: bool = false
var walk: BossTrackWalk = BossTrackWalk.new()
var reflex: BossTrackReflex = BossTrackReflex.new()
var target_r: float = 0.0
## n39 unify: the boss's row under --duel-stack; null = this layer owns every concern, as alone.
var duel: BossDuelRow = null
var _point: Vector2 = Vector2.ZERO
var _aim: Vector2 = Vector2.RIGHT
var _began: int = -1


func _init(config: BossTrackRow) -> void:
	row = config


## Called only by the explicit brain enrolment. Embedded fights keep their own defaults.
static func enrol(id: StringName) -> BossTrack:
	if not LaunchArgs.on(FLAG):
		return null
	var config: BossTrackRow = BossTrackRow.shipped(id)
	if config == null:
		return null
	var track: BossTrack = BossTrack.new(config)
	track.duel = BossDuelRow.of(id)
	return track


## This layer aims and plants the tell (false: the boss's own script does, BossDuelRow.windup).
func owns_windup() -> bool:
	return duel == null or duel.windup == BossDuelRow.SHARED


## This layer moves him in a recovery and between blows (BossDuelRow.between).
func owns_between() -> bool:
	return duel == null or duel.between == BossDuelRow.SHARED


## The picker and some scripts submit predictions of their own. Use one read of Rivet,
## with a single turn budget even if a windup listener also asks to aim on this tick.
## False: the boss's own script aims this tell (BossTurn.track goes on as without this layer).
func begin(f: BossFight, target: Vector2) -> bool:
	if not owns_windup():
		if f.t == 0:
			planted = false
			lost = false
		return false
	if _began == f.now():
		return true
	_began = f.now()
	planted = false
	lost = false
	var read: BossRead = f.brain.seen
	var at: Vector2 = f.body.pos + read.rel if read.dist > 0.0 else target
	var reach: float = _follow(f, at)
	f.origin = BossTrackSpot.place(f, reach)
	return true


static func moves_tick(f: BossFight, target: Vector2, radius: float) -> float:
	if f.track == null:
		return f.moves.tick(f, target, radius)
	return f.track.tick(f, target, radius)


## Runs the normal moves tick exactly once. On the plant tick a script that places a
## lunge relative to the locked aim must see that aim before it chooses the destination.
func tick(f: BossFight, target: Vector2, radius: float) -> float:
	target_r = radius
	reflex.read(f)
	if not owns_windup():
		return _beside(f, target, radius)
	var following: bool = f.state == BossFight.State.WINDUP and not planted
	var reach: float = 0.0
	if following:
		reach = _follow(f, target)
		planted = f.tell_left() <= row.lock_ticks and not f.plant_no_lock
	var before: Vector2 = f.body.pos
	var late: float = BossTrackWalk.moves_tick(f, target, radius)
	if following:
		f.origin = BossTrackSpot.place(f, reach)
		if planted:
			lost = not BossTrackCheck.reaches(f, target, radius)
			planted = not lost
			_point = f.origin
			_aim = f.aim
	elif f.state == BossFight.State.CHECK:
		BossTrackCheck.step(f, target, row)
	elif f.state == BossFight.State.RECOVER:
		planted = false
		walk.recover(f, before, target)
	elif planted and f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
		f.origin = _point
		f.aim = _aim
	return late


## n39 unify: the boss's own script aims and locks this tell (BossFight.locked is his lock).
## This layer drops a lost swing when the row gives it the check, and moves him afterwards.
func _beside(f: BossFight, target: Vector2, radius: float) -> float:
	var before: Vector2 = f.body.pos
	var shared_walk: bool = owns_between()
	var late: float = (
		BossTrackWalk.moves_tick(f, target, radius)
		if shared_walk
		else f.moves.tick(f, target, radius)
	)
	match f.state:
		BossFight.State.WINDUP:
			if duel.check == BossDuelRow.SHARED and f.tell_left() == row.lock_ticks:
				lost = not BossTrackCheck.reaches(f, target, radius)
		BossFight.State.CHECK:
			BossTrackCheck.step(f, target, row)
		BossFight.State.RECOVER:
			if shared_walk:
				walk.recover(f, before, target)
	return late


func write_state(out: StreamPeerBuffer) -> void:
	walk.write_state(out)
	reflex.write_state(out)
	out.put_32(_began)
	out.put_8(int(planted))
	out.put_8(int(lost))
	out.put_float(_point.x)
	out.put_float(_point.y)
	out.put_float(_aim.angle())


func _follow(f: BossFight, target: Vector2) -> float:
	var d: Vector2 = target - f.body.pos
	var lead: Vector2 = f.brain.seen.vel * row.lead_s
	var want: Vector2 = d + lead.limit_length(d.length() * 0.5)
	if want.length() > 0.01:
		f.body.facing = BossTurn.rotate(f.body.facing, want.normalized(), row.turn_dps)
	f.aim = f.body.facing
	f.origin = f.body.pos
	return want.length()
