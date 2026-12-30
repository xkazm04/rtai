class_name BlowWatch
extends ArenaHook
## n45 boss-beat: when each blow of a boss and of his helpers reaches Rivet, judged from outside
## whatever decides it. One row a blow whose active window ran: [source id (0 = the boss), row,
## tell start, arrival tick (-1 = Rivet was never in it), window start, told to be parried, touched
## him (hit, parried or rolled through)]. Reads only, after BossHook's step.

## Rivet this close to a blow's zone still had to answer it (the n43 beat log's slack).
const SPARE_M: float = 0.6


class Blow:
	extends RefCounted
	var attack: BossAttack
	var told: int
	var opens: int = -1
	var lands: int = -1
	var touched: bool = false


var boss: BossHook = null
var rows: Array[Array] = []
## Ticks with a boss up and at least one helper standing, and all ticks with the boss up.
var together: int = 0
var ticks: int = 0
## Ticks of that the helpers spent in each BossFight.State, over all of them.
var states: Dictionary[int, int] = {}
var _live: Dictionary[int, Blow] = {}


func step(stage: ArenaStage, _tick: int) -> void:
	var f: BossFight = boss.fight
	if f == null or f.state == BossFight.State.DEFEATED:
		return
	ticks += 1
	_note(f, 0, stage.arena.rivet)
	for i: int in boss.adds.fights.size():
		var a: BossFight = boss.adds.fights[i]
		_note(a, i + 1, stage.arena.rivet)
		if a.state != BossFight.State.DEFEATED:
			states[a.state] = states.get(a.state, 0) + 1
	together += int(boss.adds.standing() > 0)


## Follows the blow `f` is in; its row is written when the active window is over.
func _note(f: BossFight, id: int, r: Fighter) -> void:
	var was: Blow = _live.get(id, null)
	if f.state == BossFight.State.WINDUP and f.t == 0:
		was = Blow.new()
		was.attack = f.attack
		was.told = f.now()
		_live[id] = was
	if was == null or f.state == BossFight.State.WINDUP:
		return
	if f.state == BossFight.State.ACTIVE and was.opens < 0:
		was.opens = f.now()
	var touch: bool = was.opens >= 0 and f.attack == was.attack and (f.landed or f.was_met)
	if touch and not was.touched:
		was.touched = true
		was.lands = f.now() if was.lands < 0 else was.lands
	if f.state == BossFight.State.ACTIVE:
		if was.lands < 0 and _reaches(f, r):
			was.lands = f.now()
		return
	if was.opens < 0 and touch:  # parried on the first tick of its window
		was.opens = f.now()
	if was.opens >= 0 and was.attack.damage > 0.0:
		rows.append(
			[
				id,
				was.attack.id,
				was.told,
				was.lands,
				was.opens,
				int(was.attack.parryable),
				int(was.touched)
			]
		)
	@warning_ignore("return_value_discarded")
	_live.erase(id)


static func _reaches(f: BossFight, r: Fighter) -> bool:
	var a: BossAttack = f.attack
	var reach: float = r.radius_m + SPARE_M
	if a.shape == BossAttack.Shape.CHARGE:
		return BossZone.body_hits(f.body.pos, f.body.radius_m, a, r.pos, reach)
	return BossZone.hits(a, f.origin, f.aim, r.pos, reach)


func write_state(_out: StreamPeerBuffer) -> void:
	pass
