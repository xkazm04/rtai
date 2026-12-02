extends RefCounted
## wk 04 AI-01: what a ranged squad member does when Rivet rushes it. Read-only, like kind_tally.
## A rush entry is the first tick Rivet comes inside the member's danger_m after at least
## OUT_TICKS outside danger_m + MARGIN_M. Within WINDOW_TICKS of the entry the member either
## damages Rivet (answered), dies without having done so (free kill), or neither. "Damages" is the
## kind attribution of kind_damage.gd narrowed to this member: its kind was credited a drop in
## Rivet's HP this tick and the member itself released within the last HIT_TICKS.
## back_near_ticks: Rivet within NEAR_M and the member faces away (dot below BACK_DOT).

const Row = preload("res://dev/foes_n33/kind_row.gd")
const OUT_TICKS: int = 30
const MARGIN_M: float = 1.0
const WINDOW_TICKS: int = 90
const HIT_TICKS: int = 30
const NEAR_M: float = 6.0
const BACK_DOT: float = -0.3
const NEVER: int = -1000000


class Watch:
	extends RefCounted
	var out_ticks: int = 0
	var entry: int = NEVER
	var hit: bool = false
	var last_rel: int = NEVER


## The tick being sampled, set by the caller before sample().
var tick: int = 0
var _watch: Dictionary[int, Watch] = {}
var _rows: Dictionary[int, Row] = {}
var _kinds: Dictionary[int, StringName] = {}


## A ranged squad member with a danger ring; others are not watched.
static func watched(arch: EnemyRoster.Archetype) -> bool:
	return not arch.weapon.melee and arch.danger_m > 0.0


## One living member's tick, after the step. `row` is its kind's kind_row.gd.
## Set `tick` first (the tick just stepped).
func sample(row: Row, arch: EnemyRoster.Archetype, h: Fighter, rivet: Vector2, rel: bool) -> void:
	if not watched(arch):
		return
	var uid: int = h.id
	var w: Watch = _watch.get(uid, null)
	if w == null:
		w = Watch.new()
		_watch[uid] = w
		_rows[uid] = row
		_kinds[uid] = arch.id
	var dist: float = h.pos.distance_to(rivet)
	if rel:
		w.last_rel = tick
	if dist < NEAR_M and h.facing.dot(h.pos.direction_to(rivet)) < BACK_DOT:
		row.back_near_ticks += 1
	if dist < arch.danger_m:
		if w.out_ticks >= OUT_TICKS:
			w.entry = tick
			w.hit = false
			row.rush_entries += 1
		w.out_ticks = 0
	elif dist >= arch.danger_m + MARGIN_M:
		w.out_ticks += 1


## `credited`: the kinds kind_damage.gd credited with a drop in Rivet's HP this tick.
func settle(credited: Array[StringName]) -> void:
	if credited.is_empty():
		return
	for uid: int in _watch:
		var w: Watch = _watch[uid]
		if w.hit or tick - w.entry > WINDOW_TICKS or tick - w.last_rel > HIT_TICKS:
			continue
		if credited.has(_kinds[uid]):
			w.hit = true
			_rows[uid].rush_answered += 1


## The member died (or left) this tick.
func retire(uid: int, dead: bool) -> void:
	var w: Watch = _watch.get(uid, null)
	if w == null:
		return
	if dead and not w.hit and tick - w.entry <= WINDOW_TICKS:
		_rows[uid].rush_free_kills += 1
	@warning_ignore("return_value_discarded")
	_watch.erase(uid)
