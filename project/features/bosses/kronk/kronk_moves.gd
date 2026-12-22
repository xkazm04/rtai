class_name KronkMoves
extends BossMoves
## Kronk on the shared boss framework (docs/bosses/kronk.md). Three things are his own:
## the crane boom drops the magnet anywhere in its reach (the ring of a `reach` attack is locked
## out on the floor, the body never hops); the scrap halo (KronkHalo) rides round him as arena
## bodies that stop shots, and the hurl spends it; the magnet's pull drags a caught Rivet in.
## The drag moves Rivet and the chunks are arena hostiles, so KronkHook applies both (this
## class keeps their state). The chunks are not BossMoves.bodies(): the boss bot would aim at
## the nearest one instead of at Kronk, and a player never needs to. The stuck magnet is.

var tuning: KronkTuning = KronkTuning.shipped()
var halo: KronkHalo = KronkHalo.new(tuning)
## Ticks of drag left on a caught Rivet (0 = none).
var pull_left: int = 0
var pulls: int = 0
## Why the last drag ended: &"arrived", &"rolled", &"spent", &"cut".
var pull_end: StringName = &""
## His walk and lurch under --boss-brain.
var stride: KronkStride = KronkStride.new()
## The magnet as a body Rivet can hit while a slam has it in the ground, and its jam.
var magnet: KronkMagnet = KronkMagnet.new(tuning)
## What works on this Rivet comes back, what he reads is dropped.
var adapt: KronkAdapt = KronkAdapt.new(tuning)
## Through his own blows: the slam's ring hunts Rivet until its lock, he walks on and turns.
var press: KronkPress = KronkPress.new()
## The arena record's centre (the heaps lie round it): set once by bind().
var yard_origin: Vector2 = Vector2.ZERO
## A blow that cost Rivet hp throws him (KronkHook): the way, and the metres still to go.
var shove_dir: Vector2 = Vector2.ZERO
var shove_left: float = 0.0
## The tick of his last blow that cost Rivet hp and whether it was a heavy one (the view's
## hit-stop and shake); -1 before the first.
var hit_tick: int = -1
var hit_heavy: bool = false
## Landings whose next blow was a land row (the lurch's follow-up).
var land_follows: int = 0
var _heaps: Array[Rect2] = []
var _heavy_done: bool = false
var _duel: bool = false


func bind(f: BossFight, _rng: RngRegistry) -> void:
	yard_origin = f.body.pos - f.spec.arena.boss_at
	for h: Rect2 in tuning.heaps:
		_heaps.append(Rect2(h.position + yard_origin, h.size))
	halo.fill(f.body.pos)
	var errs: Array[Error] = [
		f.attack_active.connect(_on_active.bind(f)),
		f.attack_recovered.connect(adapt.note.bind(f)),
		f.attack_recovered.connect(_on_recovered.bind(f)),
		f.defeated.connect(func() -> void: halo.hurl(f.now())),
	]
	assert(errs.all(func(e: Error) -> bool: return e == OK))


## Every tick, every state: a reach attack's ring goes out on the floor on the tell's first
## tick, the halo turns, and the hurl waits for a halo worth hurling.
func tick(f: BossFight, target: Vector2, target_r: float) -> float:
	if f.state == BossFight.State.WINDUP and f.t == 1 and f.attack.id in tuning.reach_attacks:
		f.origin = reach_spot(f, target)
		f.locked = true
	if f.brain != null and not _duel:  # the duel's own row numbers, once, before any pick
		_duel = true
		KronkDuel.apply(f, tuning)
	if f.brain != null:
		press.step(f, self, target)
	halo.step(f.body.pos)
	magnet.step(f)
	var quake: float = 0.0
	if KronkQuake.hits(stride, f.now(), f.body.pos, target, target_r):
		quake = tuning.quake_damage  # the storm lurch came down beside him
	if halo.count() < tuning.hurl_min and tuning.hurl_attack != &"":
		var ready: int = f.ready_at.get(tuning.hurl_attack, 0)
		f.ready_at[tuning.hurl_attack] = maxi(ready, f.now() + 2)
	return quake


## Between blows under --boss-brain: his own walk and lurch (KronkStride), not the default.
func brain_step(f: BossFight, brain: BossBrain) -> void:
	if _heavy_done:  # the recovery was the player's turn: no second wait on top of it
		f.t = maxi(f.t, BossPicker.gap(f) - tuning.heavy_gap_ticks)
		_heavy_done = false
	stride.eager = magnet.jammed(f.now())  # no magnet: he has to come in
	stride.step(f, brain, tuning)
	if stride.just_landed:
		stride.just_landed = false
		land_follows += KronkLanding.follow(f, brain.seen.dist, tuning.land_rows)


## His own arena body besides the halo: the magnet while it is in the ground (BossHook keeps
## it in the hostiles, the boss bot aims at it when it is the nearest thing).
func bodies() -> Array[Fighter]:
	var out: Array[Fighter] = []
	if magnet.stuck:
		out.append(magnet.body)
	return out


## The duel bot strikes a stuck magnet in reach before him.
func strike_first(me: Vector2, within: float, boss: Fighter) -> Fighter:
	var b: Fighter = magnet.body
	return b if magnet.stuck and me.distance_to(b.pos) - b.radius_m < within else boss


## A stun this short does not daze him (BossHook): a pistol round does not stop a giant.
func shrugs(ticks: int) -> bool:
	return ticks < tuning.shrug_ticks


## Where the boom drops the magnet for the tell that just began: on Rivet (led by his motion
## under --boss-brain), clamped into the boom's reach from the body's centre.
## `lead` ticks of Rivet's motion (-1 = the row's own lead).
func reach_spot(f: BossFight, target: Vector2, lead: int = -1) -> Vector2:
	var led: Vector2 = target
	if f.brain != null:
		led += f.brain.seen.vel * ((f.attack.lead if lead < 0 else lead) * SimClock.TICK_DT)
		led += BossMind.aside(f, target)  # n43: the cut to his usual side
	return clamp_reach(f, led)


## `at` brought into the boom's reach from the body's centre.
func clamp_reach(f: BossFight, at: Vector2) -> Vector2:
	var d: Vector2 = at - f.body.pos
	var dir: Vector2 = d.normalized() if d.length() > 0.01 else f.aim
	return f.body.pos + dir * clampf(d.length(), tuning.reach_min_m, tuning.reach_max_m)


## KronkHook: the pull attack caught Rivet this tick.
func grab() -> void:
	pull_left = tuning.pull_ticks
	pulls += 1
	pull_end = &""


## KronkHook: the drag is over (`why`: arrived, rolled, spent, cut).
func release(why: StringName) -> void:
	pull_left = 0
	pull_end = why


## The storm (under --boss-brain): his lurch lands as a quake and comes more often, the halo
## turns faster.
func phase_entered(f: BossFight, phase: int) -> void:
	if f.brain == null or phase < tuning.storm_phase:
		return
	KronkQuake.storm(stride, tuning)
	halo.spin_k = tuning.storm_spin_k


## The way out of a storm lurch's coming landing (the bot reads it like a tell).
func threat_away(at: Vector2, r: float) -> Vector2:
	return KronkQuake.away(stride, at, r)


func solids() -> Array[Rect2]:
	return _heaps


func telemetry() -> Dictionary:
	return {
		"pulls": pulls,
		"hurls": halo.hurls,
		"chunks_shot": halo.shot,
		"halo": halo.count(),
		"lurches": stride.lurches,
		"backsteps": stride.backsteps,
		"land_follows": land_follows,
		"magnet_hits": magnet.hits,
		"magnet_taken": magnet.taken,
		"jams": magnet.jams,
		"adapt": adapt.k.duplicate(),
		"press": press.telemetry(),
	}


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	out.put_32(pull_left)
	out.put_32(pulls)
	halo.write_state(out)
	if stride.used:  # only under --boss-brain: the hash without it is the base's
		stride.write_state(out)
	if magnet.used:
		magnet.write_state(out)
	if adapt.used:
		adapt.write_state(out)
		out.put_float(shove_left)
		out.put_32(int(_heavy_done))
	if press.used:
		press.write_state(out)


func _on_recovered(id: StringName, f: BossFight) -> void:
	var a: BossAttack = f.spec.attacks.get(id)
	_heavy_done = f.brain != null and a != null and a.tier == &"heavy"


func _on_active(id: StringName, f: BossFight) -> void:
	if id == tuning.hurl_attack:
		halo.hurl(f.now())
