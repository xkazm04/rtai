class_name KrumpStrikes
extends RefCounted
## The extra shells of Krump's airstrike (krump.json `strikes`): after the attack's own ring, each
## shell is told for its whole tell on a ring fixed where Rivet was heading when it was called,
## lands once, and is gone (nothing stays on the floor). KrumpMoves steps them every tick and
## hands the damage to the fight as a late hit; the bot reads threat_away() like a player.


class Shell:
	extends RefCounted
	var at: Vector2 = Vector2.ZERO
	## Ticks until its tell starts (it is not on the floor yet), then ticks until it lands.
	var wait: int = 0
	var left: int = 0


var table: KrumpTable
var shells: Array[Shell] = []
var called: int = 0
var landed: int = 0
## Shells that landed this tick (views: the burst).
var burst: Array[Vector2] = []
## The airstrike's own ring this attack (INF = not placed yet).
var _ring_at: Vector2 = Vector2.INF


func _init(p_table: KrumpTable) -> void:
	table = p_table


## The airstrike's ring stands where Rivet was heading (`vel` m/s) when the tell began, not on
## the suit; it is fixed for the whole tell (a step out dodges). Phase 2 calls the extra shells
## with it. KrumpMoves asks every tick.
func place(f: BossFight, target: Vector2, vel: Vector2) -> void:
	var live: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if not live or f.attack == null or f.attack.id != KrumpMoves.AIRSTRIKE:
		_ring_at = Vector2.INF
		return
	if _ring_at == Vector2.INF:
		_ring_at = target + vel * (f.attack.lead * SimClock.TICK_DT)
		call_in(table.strike_extra[mini(f.phase, table.strike_extra.size() - 1)])
	f.origin = _ring_at
	f.locked = true


## Queues `count` shells, the first `every` ticks from now.
func call_in(count: int) -> void:
	for i: int in count:
		var s: Shell = Shell.new()
		s.wait = table.strike_every * (i + 1)
		s.left = table.strike_tell
		shells.append(s)
	called += maxi(count, 0)


## One tick: a waiting shell locks its ring ahead of Rivet (`vel` m/s) when its tell starts; a
## told one counts down and lands. Returns the damage on a body of radius `r` at `target`.
func step(target: Vector2, r: float, vel: Vector2) -> float:
	var hit: float = 0.0
	burst.clear()
	for s: Shell in shells.duplicate():
		if s.wait > 0:
			s.wait -= 1
			if s.wait == 0:
				s.at = target + vel * (table.strike_lead * SimClock.TICK_DT)
			continue
		s.left -= 1
		if s.left > 0:
			continue
		shells.erase(s)
		burst.append(s.at)
		if s.at.distance_to(target) <= table.strike_radius_m + r:
			hit += table.strike_damage
			landed += 1
	return hit


## The way out of a told shell's ring for a body at `at` with clearance `r`, or zero.
func threat_away(at: Vector2, r: float) -> Vector2:
	for s: Shell in shells:
		if s.wait == 0 and s.at.distance_to(at) <= table.strike_radius_m + r:
			var out: Vector2 = at - s.at
			return out.normalized() if out.length() > 0.01 else Vector2.RIGHT
	return Vector2.ZERO


## 0..1 through a told shell's tell (views grow the ring).
func progress(s: Shell) -> float:
	return 1.0 - float(s.left) / float(table.strike_tell)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(shells.size())
	out.put_32(called)
	out.put_32(landed)
	for s: Shell in shells:
		out.put_32(s.wait)
		out.put_32(s.left)
