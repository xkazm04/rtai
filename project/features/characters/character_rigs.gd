class_name CharacterRigs
extends Node2D
## The characters view: full cutout rigs for the nearest MAX_FULL people within RADIUS_M of the
## focus (LOD 0), the baked crowd atlas for everyone else (LOD 1, drawn by the city's MultiMesh
## people layer). Render-side: it reads the 60 Hz tick from ctx.clock and steps each full rig
## once per sim tick with TICK_DT (never a frame delta), draws no RNG stream, writes no state.
## Integration: setup(ctx) at load, fill `feed` every tick, set `focus` and `zoom`, give the people
## layer `atlas` + CrowdAtlas.clip_table(); rows not full_row(i) draw from it (baked_cell(i, t)).

const MAX_FULL: int = 16
## LOD 0b: past the nearest FULL_RATE rigs, a rig poses on alternate ticks with twice the step (the
## gait phase and planted feet stay true); past HALF_RATE, every 4th tick with four times the step
## (LOD 0c). The rig still moves to its sim position every frame; only the limbs pose at 30 / 15 Hz.
const FULL_RATE: int = 4
const HALF_RATE: int = 8
## At arena zoom (64 px/m) the rigs are large and few: no quarter tier (past HALF_RATE: half rate).
const ARENA_ZOOM: float = 1.9
const RADIUS_M: float = 14.0
## n45 (--free-spot-n45): who has a rig keeps it this far. At RADIUS_M, inside the picture, an
## officer on the line turned into the crowd's small flat drawing and back.
const HOLD_M: float = 17.5
## The nearest-N selection (a GDScript scan of the whole feed, ~0.1 ms in a riot) runs every
## SELECT_EVERY calls; between, the kept rigs only find their rows again (a native find).
const SELECT_EVERY: int = 4
const PX_PER_M: float = 32.0
const MAX_STEPS: int = 4
## Each body plan's pool also holds the fresh corpses' slots (RigSelect.CORPSE_PINS).
const PREWARM: Dictionary[int, int] = {
	BodyPlan.Kind.RIVET: 1,
	BodyPlan.Kind.COP: MAX_FULL + RigSelect.CORPSE_PINS,
	BodyPlan.Kind.PED: MAX_FULL + RigSelect.CORPSE_PINS,
}

var feed: RigFeed = RigFeed.new(512)
var focus: Vector2 = Vector2.ZERO
var zoom: float = 1.0
var atlas: CrowdAtlas = CrowdAtlas.new()
var prewarm_ms: float = 0.0
## Per-frame cost of the rig work (selection + pose steps), for the section 20 rig budget.
var last_us: int = 0
var ticks_stepped: int = 0
## How long a fresh corpse keeps its rig past the living MAX_FULL (RigSelect.fresh_dead): until it
## leaves the feed by default; a host with a crowd atlas (the city) sets CORPSE_HOLD_TICKS.
var corpse_hold_ticks: int = RigSelect.HOLD_NO_ATLAS
var rest: StreetDeadRest = StreetDeadRest.new()

## Actors who get a rig out to HOLD_M though they have none yet (officers getting out of a car).
var wanted: Dictionary[int, bool] = {}

var _hold: bool = LaunchArgs.on("--free-spot-n45")
var _clock: SimClock = null
var _last_tick: int = 0
var _pool: RigPool = RigPool.new()
var _by_actor: Dictionary[int, CutRig] = {}
var _full: PackedByteArray = PackedByteArray()
var _rank: Dictionary[int, int] = {}
var _select_in: int = 0
var _died_at: Dictionary[int, int] = {}
var _posed: Dictionary[int, bool] = {}


func setup(ctx: WorldContext) -> void:
	_clock = ctx.clock
	_last_tick = _clock.tick()
	add_child(rest)
	add_child(_pool)
	for kind: int in PREWARM:
		prewarm_ms += _pool.prewarm(kind as BodyPlan.Kind, PREWARM[kind])
	Log.info("characters", "prewarmed %d rigs in %.1f ms" % [rig_count(), prewarm_ms])


## Bakes the crowd atlas (await at load; a no-op headless). A host with a crowd has officers too.
func bake_crowd() -> void:
	SheetsAhead.attach(self, SceneSheets.street(ViewMode.shared().art))  # n45
	var baker: CrowdBaker = CrowdBaker.new()
	add_child(baker)
	await baker.bake(atlas)
	baker.queue_free()


func _process(_delta: float) -> void:
	if _clock == null:
		return
	var steps: int = clampi(_clock.tick() - _last_tick, 0, MAX_STEPS)
	_last_tick = _clock.tick()
	step_ticks(steps)


## Selection, then `steps` fixed pose steps for every full rig. Tests and benches call it directly.
func step_ticks(steps: int) -> void:
	var t0: int = Time.get_ticks_usec()
	PartMaterials.set_view(zoom)
	var d5: bool = RigDetail.set_view(zoom)
	_assign()
	for actor: int in _by_actor:
		if d5 or RigDetail.is_on(_by_actor[actor]):
			RigDetail.sync(_by_actor[actor])
	_posed.clear()
	for _k: int in steps:
		ticks_stepped += 1
		for actor: int in _by_actor:
			var every: int = rate_of(_rank[actor], zoom)
			if (ticks_stepped + actor) % every == 0 or RigCarry.hit_now(_by_actor[actor]):
				RigCarry.pose(_by_actor[actor], _posed, every)
	RigCarry.finish(_by_actor, _posed, ViewMode.shared().cards)
	last_us = Time.get_ticks_usec() - t0


## Ticks between pose steps for the rig at nearest-rank r: 1 (full), 2 (half) or 4 (quarter; half
## at arena zoom).
static func rate_of(r: int, view_zoom: float = 1.0) -> int:
	if r < FULL_RATE:
		return 1
	return 2 if r < HALF_RATE or view_zoom >= ARENA_ZOOM else 4


## A row the host is about to put. n45 (--free-spot-n45): somebody new, whom no crowd draws, is
## picked at once (an officer turning from crowd into fighter was gone until the next pick); so is
## anybody the host is `sure` nothing else draws.
func meet(known: bool, sure: bool = false) -> void:
	if not known and (_hold or sure):
		_select_in = 0


func full_row(i: int) -> bool:
	return i < _full.size() and _full[i] == 1


func full_count() -> int:
	return _by_actor.size()


func rig_count() -> int:
	var n: int = 0
	for kind: int in PREWARM:
		n += _pool.built_count(kind as BodyPlan.Kind)
	return n


func pool() -> RigPool:
	return _pool


func rig_for(actor_id: int) -> CutRig:
	return _by_actor.get(actor_id, null)


## The atlas cell of a row drawn by the crowd layer, at clip time t (s).
func baked_cell(i: int, t: float) -> int:
	var c: CrowdAtlas.Clip = CrowdAtlas.clip_of(feed, i)
	var kind: BodyPlan.Kind = feed.kinds[i] as BodyPlan.Kind
	return CrowdAtlas.cell_for(RigVariant.look_for(feed.look_of(i), feed.ids[i], kind), c, t)


func _assign() -> void:
	_select_in -= 1
	if _select_in > 0 and _remap():
		return
	_select_in = SELECT_EVERY
	var pins: Dictionary[int, int] = RigSelect.fresh_dead(
		feed, _by_actor, _died_at, ticks_stepped, corpse_hold_ticks
	)
	if not ViewMode.shared().cards:  # top's atlas corpse is a drawn body: flat views stay as they were
		pins.clear()
	var chosen: PackedInt32Array = rest.free_of(
		(
			_held(pins)
			if _hold
			else RigSelect.nearest(feed, focus, RADIUS_M * PX_PER_M, MAX_FULL, pins)
		),
		feed
	)
	@warning_ignore("return_value_discarded")
	_full.resize(feed.count)
	_full.fill(0)
	var keep: Dictionary[int, int] = {}
	_rank.clear()
	for r: int in chosen.size():
		var i: int = chosen[r]
		keep[feed.ids[i]] = i
		_rank[feed.ids[i]] = 0 if pins.has(feed.ids[i]) else r  # a fall poses at the full rate
		_full[i] = 1
	for actor: int in _by_actor.keys():
		if not keep.has(actor):
			rest.adopt(_by_actor[actor], feed)
			_pool.release(_by_actor[actor])
			@warning_ignore("return_value_discarded")
			_by_actor.erase(actor)
	rest.sync(feed)
	for actor: int in keep:
		var i: int = keep[actor]
		if not _by_actor.has(actor):
			_by_actor[actor] = _acquire(i)
		RigInput.apply(_by_actor[actor], feed, i)


## The nearest within HOLD_M, less those past RADIUS_M who neither have a rig nor are wanted.
func _held(pins: Dictionary[int, int]) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	var near: float = RADIUS_M * PX_PER_M
	for i: int in RigSelect.nearest(feed, focus, HOLD_M * PX_PER_M, MAX_FULL, pins):
		var known: bool = _by_actor.has(feed.ids[i]) or wanted.has(feed.ids[i])
		if known or feed.pos[i].distance_to(focus) <= near or feed.kinds[i] == BodyPlan.Kind.RIVET:
			@warning_ignore("return_value_discarded")
			out.append(i)
	return out


## Between selections the feed is rebuilt (rows move): each kept rig finds its row by actor id
## and takes its input. False when a kept actor left the feed (the caller then reselects).
func _remap() -> bool:
	@warning_ignore("return_value_discarded")
	_full.resize(feed.count)
	_full.fill(0)
	for actor: int in _by_actor:
		var i: int = feed.ids.find(actor)
		if i < 0 or i >= feed.count:
			return false
		_full[i] = 1
		RigInput.apply(_by_actor[actor], feed, i)
	return true


func _acquire(i: int) -> CutRig:
	var kind: BodyPlan.Kind = feed.kinds[i] as BodyPlan.Kind
	var look: RigVariant
	if kind == BodyPlan.Kind.RIVET:
		look = RigVariant.rivet()
	else:
		look = RigVariant.crowd(RigVariant.look_for(feed.look_of(i), feed.ids[i], kind))
	var rig: CutRig = _pool.acquire(kind, look, feed.pos[i], feed.face[i])
	rig.actor_id = feed.ids[i]
	return rig
