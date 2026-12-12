class_name BossDefenceOwn
extends RefCounted
## n39 unify (--duel-stack, boss_duel.json `perfect` = own): a perfectly timed parry or roll is
## paid through the boss's own answer instead of the shared knock-down. His blow ends as his lane
## wrote it (the King's stagger, Kronk's stumble, Krump's batted arm), and the perfect timing
## adds two things of the boss's own row: the parry costs his stance `perfect_k` times as much
## (the break comes sooner), and his reel is `perfect_hold` ticks longer with its punish window
## open. A perfect roll earns the same hold only when the blow then misses (rolling INTO a
## blow that outlasts the i-frames is not a read: the blow still lands, as in every boss lane).
## A boss that owns a reel has it lengthened (_reel_more: the pose stays the reel's); otherwise
## the recovery's clock is held, as the King's stagger holds it.
## A stream of hits (`stream`): own = his own stance block and break-out answer it, no shared
## brace at all; brace = the shared brace, except in a window Rivet earned (a blow of his that
## was parried or hit nothing, through its punish window and his reel): there the brace is
## down and each hit wears his stance by his own stance block, as in his lane.

const NEVER: int = -1000000

var row: BossDuelRow
## He answers a perfect parry or roll himself; a stream of hits meets his own stance block.
var perfect: bool = false
var stream: bool = false
## Perfect answers paid this way (telemetry).
var paid: int = 0
## This recovery is a window Rivet earned: the blow was parried, or it hit nothing.
var won: bool = false
## The tick of the last perfect answer that paid (BossDuelState.perfect_age).
var perfect_at: int = NEVER
var _owed: int = 0
var _at: int = NEVER
var _held: int = 0
var _k: float = 1.0
var _must_miss: bool = false


func _init(config: BossDuelRow) -> void:
	row = config
	perfect = row.perfect == BossDuelRow.OWN
	stream = row.stream == BossDuelRow.OWN


## Null with the stack off or for a boss without a row.
static func of(boss: StringName) -> BossDefenceOwn:
	var config: BossDuelRow = BossDuelRow.of(boss)
	return BossDefenceOwn.new(config) if config != null else null


## A perfect answer landed this tick (BossDefence): a parry, or a roll through the blow.
## False: this boss takes the shared opening.
func pays(f: BossFight, dodge: bool) -> bool:
	if not perfect:
		return false
	_must_miss = dodge
	_owed = row.perfect_hold
	_at = f.now()
	_k = 1.0 if dodge else row.perfect_k
	if not dodge:
		perfect_at = _at  # a roll is judged when the blow has missed
	return true


## BossStance.meet, for every parry of his blow that the shared opening did not take: the
## factor on its stance cost (read once), and the recovery that follows is a window Rivet earned.
func take_k() -> float:
	won = true
	var k: float = _k
	_k = 1.0
	return k


## Before the fight's step. The reel is handed over once his own answer has begun (his script
## judges the blow on the recovery's first tick), or dropped when the blow never recovers.
## True: Rivet's hits are the boss's own to answer this tick (no shared brace).
func step(f: BossFight) -> bool:
	if f.state != BossFight.State.RECOVER:
		won = false
	elif f.t <= 1 and not f.landed and f.attack.damage > 0.0:
		won = true  # he swung at nothing
	if _owed > 0 and f.now() > _at + 1:
		if f.state == BossFight.State.RECOVER and (f.t >= 2 or f.t < 0):
			if not (_must_miss and f.landed):
				paid += 1
				perfect_at = _at
				_held = 0 if _reel_more(f, _owed) else _owed
			_owed = 0
		elif f.state not in [BossFight.State.ACTIVE, BossFight.State.RECOVER]:
			_owed = 0
	if _held > 0 and f.state != BossFight.State.RECOVER:
		_held = 0
	elif _held > 0 and f.t >= 3:
		_held -= 1
		f.t -= 1  # the clock stands: the punish window stays open while he reels
	return his_stance(f)


## Rivet's hit wears the boss's own stance block (BossStance): always when he answers a stream
## himself, else in the window Rivet earned (the punish window, his reel).
func his_stance(f: BossFight) -> bool:
	if stream:
		return true
	var open: bool = f.t < 0 or (f.attack != null and f.t <= f.attack.punish)
	return won and f.state == BossFight.State.RECOVER and open


## The bots: this boss answers a perfect parry himself, so there is no shared opening to play
## for (no roll into the blow, a block is an answer again).
static func answers(d: BossDefence) -> bool:
	return d != null and d.own != null and d.own.perfect


## The shared opening is there to play for (the n38 bot habits: never block, roll late).
static func opens(d: BossDefence) -> bool:
	return d != null and not answers(d)


## He is held open by a perfect answer right now (views: "staggered").
func reeling() -> bool:
	return _held > 0


## Ticks his recovery is still held open past its own clock: this hold, the King's stagger,
## Kronk's set-back recovery.
func held(f: BossFight) -> int:
	var king: KingMoves = f.moves as KingMoves
	var his: int = king.wits.stagger.left if king != null else maxi(-f.t, 0)
	return _held + his


## The bosses whose scripts own a reel: the King's stagger runs longer, Kronk's recovery is
## set back further (his stumble and counter go on). False: no reel of his own to lengthen.
static func _reel_more(f: BossFight, ticks: int) -> bool:
	var king: KingMoves = f.moves as KingMoves
	if king != null:
		king.wits.stagger.left += ticks
		return true
	if f.moves is KronkMoves:
		f.t -= ticks
		return true
	return false


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_owed)
	out.put_32(_held)
	out.put_32(_at)
