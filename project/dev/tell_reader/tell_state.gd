class_name TellState
extends RefCounted
## What one foe or boss is doing on this tick, read from the clocks the game itself strikes by.

enum Doing { QUIET, TELL, BLOW, OTHER }

## A shot or swing this recent is still the blow (a salvo's rounds lie closer than this).
const BLOW_TICKS: int = 10

## A foe hit less than this long ago stands in dust and sparks: no still is about him.
const CLEAR: int = 30
const TOUGH_K: float = 8.0
const TOUGH: StringName = &"tell_reader_tough"

var id: int = 0
var pos: Vector2 = Vector2.ZERO
var doing: Doing = Doing.QUIET
var left: int = 0  # ticks until the blow (TELL only)
var what: StringName = &""  # the blow's id
var unhurt: int = 0  # ticks since he was last hit


## Every living foe of `kind`; the boss alone when `kind` is a boss's id.
static func read(stage: ArenaStage, kind: StringName) -> Array[TellState]:
	var out: Array[TellState] = []
	var boss: BossHook = boss_of(stage)
	if boss != null and boss.fight.spec.id == kind:
		out.append(of_boss(boss.fight))
		return out
	for h: Fighter in stage.arena.hostiles:
		if h.archetype == kind and h.alive() and not h.brain_owned:
			out.append(of_foe(h, stage.arena))
	return out


static func boss_of(stage: ArenaStage) -> BossHook:
	for hook: ArenaHook in stage.hooks:
		if hook is BossHook and (hook as BossHook).fight != null:
			return hook
	return null


## True while a boss's helper winds up or strikes: no picture then says "nobody".
static func helper_busy(stage: ArenaStage) -> bool:
	var boss: BossHook = boss_of(stage)
	if boss == null:
		return false
	for f: BossFight in boss.adds.fights:
		if f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
			return true
	return false


## Rivet stays whole and the kind's foes take TOUGH_K times as much before they really die. (Held
## alive by Fighter.hp_floor they still played their deaths: stills of dying men who then struck.)
static func keep_up(stage: ArenaStage, kind: StringName) -> void:
	stage.arena.rivet.hp = stage.arena.rivet.max_hp
	for h: Fighter in stage.arena.hostiles:
		if h.archetype == kind and h.alive() and not h.has_meta(TOUGH):
			h.set_meta(TOUGH, true)
			h.max_hp *= TOUGH_K
			h.hp = h.max_hp


## The boss is held at the most he had (`most`, -1 = not read yet): he never leaves the phase.
static func keep_boss(stage: ArenaStage, most: float) -> float:
	var boss: BossHook = boss_of(stage)
	if boss == null or boss.fight.state == BossFight.State.DEFEATED:
		return most
	boss.fight.body.hp = maxf(most, boss.fight.body.hp)
	return boss.fight.body.hp


## Takes the marks a wind-up is told by out of the picture (red gun tips, parry rings): those that
## were showing, to be shown again.
static func hide_marks(root: Node) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for n: Node in root.find_children("*", "Node2D", true, false):
		var mark: Node2D = n as Node2D
		if (mark is CopAimGlint or mark is StanceMarks) and mark.visible:
			mark.hide()
			out.append(mark)
	return out


static func of_boss(f: BossFight) -> TellState:
	var s: TellState = TellState.new()
	s.id = f.body.id
	s.pos = f.body.pos
	s.unhurt = CLEAR  # a boss shrugs a hit off: it never covers his body
	match f.state:
		BossFight.State.WINDUP:
			s.doing = Doing.TELL if f.attack.damage > 0.0 else Doing.OTHER
			s.left = f.tell_left()
		BossFight.State.ACTIVE:
			s.doing = Doing.BLOW
		BossFight.State.IDLE, BossFight.State.RECOVER:
			s.doing = Doing.QUIET if f.dazed == 0 else Doing.OTHER
		_:
			s.doing = Doing.OTHER
	if f.attack != null:
		s.what = f.attack.id
	return s


static func of_foe(h: Fighter, arena: CombatArena) -> TellState:
	var s: TellState = TellState.new()
	s.id = h.id
	s.pos = h.pos
	s.unhurt = arena.tick - h.hurt_tick
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	if mind == null:
		s.doing = Doing.OTHER
		return s
	var e: EnemyAgent = mind.agent
	var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
	s.left = maxi(RangedTell.left(h, arena), maxi(h.swing_left, h.tell_left))
	s.what = _weapon(h, arena, e)
	if s.left > 0:
		s.doing = Doing.TELL
	elif brain != null and brain.attacking():
		s.doing = Doing.BLOW
	elif mind.shield != null and mind.shield.lunge_left > 0:
		s.doing = Doing.BLOW
	elif arena.tick - e.shot_tick < BLOW_TICKS or h.burst_left > 0:
		s.doing = Doing.BLOW
	elif arena.tick < mind.stun_until or e.state == EnemyAgent.State.PANIC:
		s.doing = Doing.OTHER
	return s


static func _weapon(h: Fighter, arena: CombatArena, e: EnemyAgent) -> StringName:
	var tell: StanceTell = StanceTell.of(arena, h)
	return tell.weapon if tell != null else e.arch.weapon.id
