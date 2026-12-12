class_name KrumpStride
extends RefCounted
## The suit's walk between blows under --boss-brain (krump.json `stride`, n38 gap 2). The shared
## mover walks straight at Rivet at one speed; a ten-tonne suit does not. This one has WEIGHT: its
## velocity eases toward what it wants (accel_mps2 up, brake_mps2 down), so a turn is a curve and a
## stop is a plant. It CUTS OFF: it walks at where Rivet will be (his velocity x the time to get
## there, at most lead_s), so a circle round it is met ahead, not followed. It changes GEAR: inside
## stalk_m it stalks (stalk_k of its walk, sliding to the side Rivet circles to, cut_k), a Rivet
## getting away (closing faster than away_mps) gets a surge (surge_k), else it strides. It keeps
## ROOM: cover within room_m of its skin pushes its walk off it (room_k of its pace), so the duel
## is not fought pinned to the parade wall. The jet dash stays the shared mover's. Sim state:
## hashed through KrumpMoves.write_state.

enum Gear { STALK, STRIDE, SURGE }

var vel: Vector2 = Vector2.ZERO
var gear: Gear = Gear.STRIDE
## Telemetry: ticks in each gear, and the metres the cut-off led him off the straight line.
var ticks_by: Array[int] = [0, 0, 0]
var cut_m: float = 0.0
## The push off nearby cover this tick (length 0..1; KrumpHook sets it from the arena's boxes).
var room: Vector2 = Vector2.ZERO
var _cfg: Dictionary = {}
var _side: float = 1.0


func setup(cfg: Dictionary) -> void:
	_cfg = cfg


func on() -> bool:
	return not _cfg.is_empty()


## One IDLE tick of the suit's walk (KrumpMoves.brain_step, in place of the shared walk).
func step(f: BossFight, brain: BossBrain) -> void:
	var read: BossRead = brain.seen
	var cfg: Dictionary = f.spec.brain
	var dash: Dictionary = BossAttack.opt_object(cfg, "dash")
	var keep: float = BossAttack.opt(cfg, "keep_m", f.moves.keep_m)
	if brain.mover.lunging() or (brain.mover.wants_dash(f, brain, dash) and read.dist > keep):
		var was: Vector2 = f.body.pos
		brain.mover.step(f, brain)  # the jets: the shared dash, he lands moving
		vel = (f.body.pos - was) / SimClock.TICK_DT
		return
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	brain.mover.face(f, brain, to)
	drive(f, wanted(f, read, keep))
	ticks_by[gear] += 1


## One tick of the suit's weight: its velocity eases toward `want` (m/s) and carries it.
func drive(f: BossFight, want: Vector2) -> void:
	var up: bool = want.length() > vel.length()
	var rate: float = num("accel_mps2", 6.0) if up else num("brake_mps2", 10.0)
	vel = vel.move_toward(want, rate * SimClock.TICK_DT)
	f.body.pos += vel * SimClock.TICK_DT


## The velocity he wants this tick (m/s): toward the cut-off point in this tick's gear.
func wanted(f: BossFight, read: BossRead, keep: float) -> Vector2:
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps) * f.moves.speed_k
	gear = pick_gear(read)
	var k: float = 1.0
	if gear == Gear.STALK:
		k = num("stalk_k", 1.0)
	elif gear == Gear.SURGE:
		k = num("surge_k", 1.0)
	var goal: Vector2 = cut_off(read, mps * k)
	var dir: Vector2 = goal.normalized() if goal.length() > 0.01 else Vector2.ZERO
	cut_m += absf(dir.cross(read.rel / maxf(read.dist, 0.01))) * mps * k * SimClock.TICK_DT
	var move: Vector2 = dir if read.dist > keep else Vector2.ZERO
	if gear == Gear.STALK:  # slide to the side he circles to: meet him there
		if absf(read.orbit_dps) >= num("cut_dps", 30.0):
			_side = signf(read.orbit_dps)
		move += (read.rel / maxf(read.dist, 0.01)).orthogonal() * _side * num("cut_k", 0.0)
	return (move + room * num("room_k", 0.0)).limit_length(1.0) * mps * k


## STALK inside stalk_m (unless he is getting away), SURGE on a Rivet getting away, else STRIDE.
func pick_gear(read: BossRead) -> Gear:
	if read.closing < -num("away_mps", INF) and read.dist > num("stalk_m", 0.0) * 0.5:
		return Gear.SURGE
	if read.dist <= num("stalk_m", 0.0):
		return Gear.STALK
	return Gear.STRIDE


## Rivet's place when this walk could get there (his velocity x the time, at most lead_s),
## relative to the boss (m).
func cut_off(read: BossRead, mps: float) -> Vector2:
	var t: float = minf(read.dist / maxf(mps, 0.5), num("lead_s", 0.0))
	return read.rel + read.vel * t


## The push off `boxes` for a body at `at` with `radius` (m): away from each box nearer than
## room_m to its skin, stronger the nearer, at most 1.
func room_from(boxes: Array[Rect2], at: Vector2, radius: float) -> Vector2:
	var room_m: float = num("room_m", 0.0)
	var push: Vector2 = Vector2.ZERO
	if room_m <= 0.0:
		return push
	for box: Rect2 in boxes:
		var off: Vector2 = at - at.clamp(box.position, box.end)
		var gap: float = off.length() - radius
		if off.length() > 0.01 and gap < room_m:
			push += off.normalized() * (1.0 - maxf(gap, 0.0) / room_m)
	return push.limit_length(1.0)


func num(key: String, fallback: float) -> float:
	return BossAttack.opt(_cfg, key, fallback)


func telemetry() -> Dictionary:
	return {
		"stalk_s": snappedf(ticks_by[Gear.STALK] / 60.0, 0.1),
		"stride_s": snappedf(ticks_by[Gear.STRIDE] / 60.0, 0.1),
		"surge_s": snappedf(ticks_by[Gear.SURGE] / 60.0, 0.1),
		"cut_m": snappedf(cut_m, 0.1),
	}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(vel.x)
	out.put_float(vel.y)
	out.put_float(_side)
	out.put_32(gear)
