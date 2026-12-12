class_name ServoStutter
extends RefCounted
## A parried rotor stutters (n37; --boss-brain only, servo.json `duel.stutter`). When Rivet parries
## a blow that one pad leads (the stance cuts its active window short), that pad's rotor chokes for
## stutter s: every row it leads waits that long (its cooldown is pushed out), so the parry takes a
## part of his kit away for a while and the fight turns on what the other pad can still do. The rig
## draws the choked pad slowed, jerking and smoking. No `stutter` block: a parry is as before.
## n38 (gap 4): any parried blow also reels him: every row of his phase waits `reel_s`, which
## outlasts the recovery and the chain windows, so a parry is a free follow-up, not a trade.

## Pad side (+1 right, -1 left) -> its choked-until tick (0 = turning freely).
var until: Dictionary[int, int] = {1: 0, -1: 0}
## Row id -> the pad (+1 / -1) that leads it.
var pads: Dictionary[StringName, int] = {}
var ticks: int = 0
var reel_ticks: int = 0
## Stutters begun, and reels (telemetry).
var count: int = 0
var reels: int = 0
## The tick the running reel ends (ServoFootwork holds his ground until then).
var reel_until: int = 0
var _last_state: BossFight.State = BossFight.State.IDLE
var _last_t: int = 0


## From servo.json `duel` (no `stutter`: off).
static func from_row(duel: Dictionary) -> ServoStutter:
	var st: ServoStutter = ServoStutter.new()
	var row: Dictionary = BossAttack.opt_object(duel, "stutter")
	st.ticks = BossAttack.ticks(BossAttack.opt(row, "s", 0.0))
	st.reel_ticks = BossAttack.ticks(BossAttack.opt(row, "reel_s", 0.0))
	var rows: Dictionary = BossAttack.opt_object(row, "pads")
	for id: Variant in rows.keys():
		st.pads[StringName(str(id))] = 1 if BossAttack.opt(rows, str(id), 1.0) > 0.0 else -1
	return st


## Every tick (ServoDuel.step, after BossFight.step counted the tick): a blow whose active window
## ended early was parried (BossStance.meet -> BossFight.cut_short); its pad chokes.
func step(f: BossFight) -> void:
	var cut: bool = (
		f.state == BossFight.State.RECOVER
		and f.t == 1
		and _last_state == BossFight.State.ACTIVE
		and _last_t < f.attack.active
	)
	_last_state = f.state
	_last_t = f.t
	if cut and reel_ticks > 0:
		reels += 1
		reel_until = f.now() + reel_ticks
		_wait(f, f.spec.phases[f.phase].attacks, reel_until)
	if not cut or ticks <= 0 or not pads.has(f.attack.id):
		return
	var pad: int = pads[f.attack.id]
	until[pad] = f.now() + ticks
	count += 1
	var led: Array[StringName] = []
	for id: StringName in pads:
		if pads[id] == pad:
			led.append(id)
	_wait(f, led, until[pad])


## Rows `ids` wait until tick `to` at least.
static func _wait(f: BossFight, ids: Array[StringName], to: int) -> void:
	for id: StringName in ids:
		var ready: int = f.ready_at.get(id, 0)
		f.ready_at[id] = maxi(ready, to)


## 0 turning freely .. 1 just choked, for pad `s` (-1 / +1) at tick `now` (the rig's read).
func choke(s: float, now: int) -> float:
	var left: int = until[1 if s > 0.0 else -1] - now
	return clampf(float(left) / float(maxi(ticks, 1)), 0.0, 1.0)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(until[1])
	out.put_32(until[-1])
	out.put_32(count)
	out.put_32(reels)
	out.put_32(reel_until)
	out.put_32(_last_state)
	out.put_32(_last_t)


## How choked pad `s` of `f`'s Servo is now, 0 without the duel (the rig's read).
static func of(f: BossFight, s: float) -> float:
	var m: ServoMoves = f.moves as ServoMoves
	if m == null or m.duel == null:
		return 0.0
	return m.duel.stutter.choke(s, f.now())


## `f`'s Servo is reeling from a parry now (no step back out of the opening it gave).
static func reeling(f: BossFight) -> bool:
	var m: ServoMoves = f.moves as ServoMoves
	return m != null and m.duel != null and f.now() < m.duel.stutter.reel_until
