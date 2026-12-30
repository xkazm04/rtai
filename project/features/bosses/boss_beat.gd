class_name BossBeat
extends RefCounted
## n45 (`--boss-beat-n45`): a boss and his helpers take turns. The boss leads and knows nothing of
## it. His blow and his helpers' stand in one ConductorCalendar, and a helper whose blow would reach
## Rivet within `boss_beat` ticks of another one keeps his arm raised, still turning with Rivet,
## until his moment is free. From there he always needs `boss_cue` ticks to strike, so the release
## can be read. What he waits comes off the idle end of his own cooldown: he strikes as often.

const FLAG: String = "--boss-beat-n45"
## A helper's lunge that ends this far short of Rivet strikes the air: it needs no turn, takes none.
const SHORT_M: float = 1.0

var calendar: ConductorCalendar = ConductorCalendar.new()
var rules: ConductorRules = ConductorRules.shipped()
## Ticks the helpers have waited, over all of them (telemetry of the dev lab).
var held: int = 0
## n45 --seen-helper-n45: he who strikes stands where he can be seen. Null with it off.
var seen: HelperSeen = null
## n45 --cult-apart-n45: no helper walks into another. Null with it off.
var apart: GuardApart = null
var _boss: BossFight


## Null with the flag off.
static func enrol(boss: BossFight, ground: Rect2 = Rect2()) -> BossBeat:
	if not LaunchArgs.on(FLAG):
		return null
	var b: BossBeat = BossBeat.new()
	b._boss = boss
	b.seen = HelperSeen.enrol(boss, ground)
	b.apart = GuardApart.enrol(ground)
	return b


## Before the helpers step on `tick` (the boss steps after them).
func step(helpers: Array[BossFight], tick: int, r: Fighter) -> void:
	if seen != null:
		seen.look(r.pos)
	calendar.wipe()
	_book(_boss, tick, r)
	var asking: Array[BossFight] = []
	for f: BossFight in helpers:
		if f.state == BossFight.State.WINDUP:
			asking.append(f)
		elif f.state == BossFight.State.ACTIVE and not short(f, r):
			_book(f, tick, r)
	asking.sort_custom(_goes_first)
	for f: BossFight in asking:
		if f.tell_left() > rules.boss_cue or short(f, r):
			continue
		var at: int = lands(f, tick, r)
		if calendar.clear(f.body.id, at, rules.boss_beat):
			calendar.book(f.body.id, at, at)
		else:
			_hold(f)


## Whoever raised his arm first strikes first (a blow's cooldown runs from its first tick). He who
## stands behind the boss's drawing lets one who stands free go before him, for his patience.
func _goes_first(a: BossFight, b: BossFight) -> bool:
	var since_a: int = a.ready_at[a.attack.id]
	var since_b: int = b.ready_at[b.attack.id]
	if seen != null:
		since_a += int(seen.covered(a.body.pos)) * seen.rules.seen_wait
		since_b += int(seen.covered(b.body.pos)) * seen.rules.seen_wait
	return since_a < since_b or (since_a == since_b and a.body.id < b.body.id)


## The tick `f`'s blow reaches Rivet, from what his body does now: the rest of the tell, then a
## charge's run up to him.
static func lands(f: BossFight, tick: int, r: Fighter) -> int:
	var a: BossAttack = f.attack
	var run: int = 0
	if a.shape == BossAttack.Shape.CHARGE and a.move_mps > 0.0:
		var gap: float = f.body.pos.distance_to(r.pos) - f.body.radius_m - r.radius_m
		gap = maxf(gap - a.width_m * 0.5, 0.0)
		run = mini(ceili(gap / (a.move_mps * SimClock.TICK_DT)), a.active)
	return tick + maxi(f.tell_left() - 1, 0) + run


## Rivet is well out of the lunge `f` is making.
static func short(f: BossFight, r: Fighter) -> bool:
	var a: BossAttack = f.attack
	var from: Vector2 = f.body.pos if f.state == BossFight.State.WINDUP else f.origin
	var most: float = a.range_m + f.body.radius_m + a.width_m * 0.5 + r.radius_m + SHORT_M
	return a.shape == BossAttack.Shape.CHARGE and from.distance_to(r.pos) > most


## A blow under way has its place; one that has struck, or whose window just closed, was the last.
func _book(f: BossFight, tick: int, r: Fighter) -> void:
	if f.attack == null or f.attack.damage <= 0.0:
		return
	if f.state == BossFight.State.WINDUP or (f.state == BossFight.State.ACTIVE and not f.landed):
		calendar.book(f.body.id, lands(f, tick, r), tick)
		if f.state == BossFight.State.ACTIVE:
			calendar.last = maxi(calendar.last, tick)


## One tick of waiting: the arm sinks back to where the cue begins, then stays there, and the aim is
## Rivet's again.
func _hold(f: BossFight) -> void:
	held += 1
	f.locked = false
	f.t -= 1 if f.tell_left() == rules.boss_cue else 2


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(calendar.last)
	if seen != null:
		seen.write_state(out)
	if apart != null:
		apart.write_state(out)
