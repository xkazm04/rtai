class_name PictureWatch
extends RefCounted
## n45 in-picture (dev): every blow or round a foe STARTS (the first tick of his wind-up, or of the
## blow when there was none), how much of him the picture shows then, and what the foes outside the
## picture do meanwhile. Reads only. A row of `starts`: [tick, kind, blow, how much of him is
## shown, across and up from Rivet, told (0 = no wind-up before it)].

const OUT: float = 0.5
## Quiet for this long, the next blow is a new one (the rounds of a burst lie closer).
const QUIET: int = 16
const STILL_MPS: float = 0.3
const DT: float = SimClock.TICK_DT


class Man:
	extends RefCounted
	var kind: StringName
	var busy_at: int = -1000
	var at: Vector2 = Vector2.INF
	var been_in: bool = false
	var out_run: int = 0


var frame: PictureFrame = PictureFrame.new()
var starts: Array[Array] = []
var hp_lost: float = 0.0
var ticks: int = 0
## Ticks over all foes: alive, out of the picture, of those standing still; and the metres they
## came nearer meanwhile. `after` counts only those who had been in the picture before.
var sums: Dictionary[String, float] = {}
var longest_out: int = 0
## Every spell outside after having been inside (ticks).
var spells: Array[int] = []
var _men: Dictionary[int, Man] = {}
var _rivet: Fighter = null


func bind(arena: CombatArena) -> void:
	_rivet = arena.rivet
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_on_damaged)


func _on_damaged(h: Fighter, amount: float, _w: StringName, _at: Vector2, _k: float) -> void:
	hp_lost += amount if h == _rivet else 0.0


## After the stage's step. `boss` null where there is none.
func arena_step(arena: CombatArena, boss: BossHook, tick: int) -> void:
	ticks += 1
	_rivet = arena.rivet
	if boss != null and boss.fight != null:
		_boss(boss.fight, tick)
		for f: BossFight in boss.adds.fights:
			_boss(f, tick)
	if arena.squad_ai == null:
		return
	for h: Fighter in arena.hostiles:
		if h.alive() and not h.brain_owned and arena.squad_ai.minds.has(h.id):
			_foe(h, arena, tick)


func _boss(f: BossFight, tick: int) -> void:
	if f.state == BossFight.State.DEFEATED:
		return
	var tall: float = BossBody.shipped().drawn_h_m(f.spec.id, BossBody.phase_of(f), 2.0)
	var size: Vector2 = Vector2(f.body.radius_m * 2.0, tall * InPicture.TALL_K)
	var began: bool = f.state == BossFight.State.WINDUP and f.t == 0
	var blow: StringName = f.attack.id if f.attack != null else &""
	@warning_ignore("return_value_discarded")
	_note(f.body.id, f.spec.id, f.body.pos, size, tick)
	if began:
		_start(f.spec.id, blow, f.body.pos, size, Vector2i(tick, 1))


func _foe(h: Fighter, arena: CombatArena, tick: int) -> void:
	var s: TellState = TellState.of_foe(h, arena)
	var size: Vector2 = UnseenSight.size_of(h.archetype)
	var m: Man = _note(h.id, h.archetype, h.pos, size, tick)
	if s.doing != TellState.Doing.TELL and s.doing != TellState.Doing.BLOW:
		return
	if tick - m.busy_at > QUIET:
		var told: int = int(s.doing == TellState.Doing.TELL)
		_start(h.archetype, s.what, h.pos, size, Vector2i(tick, told))
	m.busy_at = tick


## The city's own officers and their rounds (SimConst.M_AIM is their wind-up).
func city_step(snap: PackedFloat64Array, at: Vector2, tick: int) -> void:
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var mode: int = int(snap[r + 2])
		if int(snap[r + 1]) != SimConst.K_COP or mode in [SimConst.M_DEAD, SimConst.M_DOWN]:
			continue
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if p.distance_to(at) > 45.0:
			continue
		var id: int = -1000 - int(snap[r])
		# who is not after him strolls along his pavement: outside the picture that is no fault
		var strolls: bool = mode != SimConst.M_AIM and snap[r + 8] > 0.1 and snap[r + 8] < 2.0
		var who: StringName = &"strolling cop" if strolls else &"street cop"
		var m: Man = _note(id, who, p, UnseenSight.MAN, tick)
		if mode != SimConst.M_AIM and snap[r + 10] < FootHunt.JUST_FIRED_S:
			continue
		if tick - m.busy_at > QUIET:
			var told: int = int(mode == SimConst.M_AIM)
			_start(&"street cop", &"pistol", p, UnseenSight.MAN, Vector2i(tick, told))
		m.busy_at = tick


func _start(kind: StringName, blow: StringName, at: Vector2, size: Vector2, when: Vector2i) -> void:
	var off: Vector2 = at - frame.eye
	var shown: float = snappedf(frame.share(at, size), 0.01)
	starts.append([when.x, kind, blow, shown, snappedf(off.x, 0.1), snappedf(off.y, 0.1), when.y])


func _note(id: int, kind: StringName, at: Vector2, size: Vector2, tick: int) -> Man:
	var m: Man = _men.get(id)
	if m == null:
		m = Man.new()
		m.kind = kind
		_men[id] = m
	_add("alive", 1.0)
	if frame.share(at, size) >= OUT:
		if m.out_run > 0 and m.been_in:
			spells.append(m.out_run)
		m.been_in = true
		m.out_run = 0
	else:
		m.out_run += 1
		_add("out", 1.0)
		_outside(m, at, "all_")
		if m.been_in:
			_add("after", 1.0)
			_add("after:" + kind, 1.0)
			_outside(m, at, "after_")
			longest_out = maxi(longest_out, m.out_run)
	m.at = at
	if tick < 0:
		m.busy_at = tick
	return m


func _outside(m: Man, at: Vector2, which: String) -> void:
	if m.at == Vector2.INF:
		return
	_add(which + "still", float(at.distance_to(m.at) < STILL_MPS * DT))
	_add(which + "nearer", m.at.distance_to(frame.eye) - at.distance_to(frame.eye))


func _add(key: String, much: float) -> void:
	sums[key] = sums.get(key, 0.0) + much


func to_dict() -> Dictionary:
	return {
		"ticks": ticks,
		"hp_lost": snappedf(hp_lost, 0.1),
		"starts": starts,
		"sums": sums,
		"longest_out": longest_out,
		"spells": spells,
	}
