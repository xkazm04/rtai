class_name FuzzBossWatch
extends RefCounted
## What each boss of a waves run did, for the hunt's row (`boss` in hunt.jsonl): every step of his
## that crossed a solid and in which move, the tells he began, dropped and struck, and how long he
## stood in reach doing nothing (BossGaps). Reads only, after the rules.

const IN_M: float = 0.1


class Seen:
	var hook: BossHook
	var pos: Vector2
	var state: BossFight.State = BossFight.State.IDLE
	var attack: StringName = &""
	var ticks: int = 0
	var begun: Dictionary[StringName, int] = {}
	var struck: Dictionary[StringName, int] = {}
	var dropped: Dictionary[StringName, int] = {}
	var crossed: Array[Dictionary] = []


## `hunt --boss-phase=<n>`: bosses start in this phase (1-based), to see the later moves often. The
## tapes of such a hunt do not replay: the game has no such start on the street.
static var from_phase: int = 1

var _play: WavePlay
var _seen: Array[Seen] = []


func _init(play: WavePlay) -> void:
	_play = play


func step() -> void:
	for h: ArenaHook in _play.session.stage.hooks:
		var hook: BossHook = h as BossHook
		if hook != null and hook.fight != null:
			_step(_of(hook), hook.fight)


func to_rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Seen in _seen:
		var gaps: BossGaps = s.hook.meter.gaps
		var told: Dictionary = s.hook.fight.moves.telemetry()
		if s.hook.fight.moves is TorqueMoves:
			told["kick_ways"] = (s.hook.fight.moves as TorqueMoves).way.telemetry()
		(
			out
			. append(
				{
					"id": String(s.hook.fight.spec.id),
					"ticks": s.ticks,
					"begun": s.begun,
					"struck": s.struck,
					"dropped": s.dropped,
					"crossed": s.crossed,
					"free_in": gaps.free_in,
					"idle_in": gaps.idle_in,
					"idle_why": gaps.idle_why.duplicate(),
					"hp_frac": s.hook.fight.hp_frac(),
					"moves": told,
				}
			)
		)
	return out


func _of(hook: BossHook) -> Seen:
	for s: Seen in _seen:
		if s.hook == hook:
			return s
	var fresh: Seen = Seen.new()
	fresh.hook = hook
	fresh.pos = hook.fight.body.pos
	_seen.append(fresh)
	if from_phase > 1:
		hook.fight.start(from_phase - 1)
	return fresh


func _step(s: Seen, f: BossFight) -> void:
	if f.state == BossFight.State.DEFEATED:
		return
	s.ticks += 1
	var was: BossFight.State = s.state
	if f.state != was and f.attack != null:
		if f.state == BossFight.State.WINDUP:
			_add(s.begun, f.attack.id)
		elif f.state == BossFight.State.ACTIVE:
			_add(s.struck, f.attack.id)
		elif was == BossFight.State.WINDUP:
			_add(s.dropped, s.attack)
	_cross(s, f)
	s.state = f.state
	s.attack = f.attack.id if f.attack != null else &""
	s.pos = f.body.pos


func _cross(s: Seen, f: BossFight) -> void:
	for box: Rect2 in _play.session.stage.walls.boxes:
		var core: Rect2 = box.grow(-IN_M)
		if not core.has_area() or core.has_point(s.pos) or core.has_point(f.body.pos):
			continue
		if ArenaWalls._crosses(core, s.pos, f.body.pos):
			(
				s
				. crossed
				. append(
					{
						"tick": _play.session.tick() - 1,
						"attack": String(f.attack.id) if f.attack != null else "",
						"state": BossFight.State.keys()[f.state],
						"m": snappedf(s.pos.distance_to(f.body.pos), 0.01),
						"box": str(box),
						"own_car": box in f.moves.solids(),
					}
				)
			)


static func _add(to: Dictionary[StringName, int], id: StringName) -> void:
	to[id] = to.get(id, 0) + 1
