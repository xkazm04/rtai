class_name BossDefenceOwn
extends RefCounted
## n39 unify (--duel-stack, boss_duel.json `perfect` = own): a perfectly timed parry or roll is
## paid through the boss's own answer, not the shared knock-down. His blow ends as his lane wrote
## it (the King's stagger, Kronk's stumble, Krump's batted arm) and the timing adds two things of
## his row: the parry costs his stance `perfect_k` times as much, and his reel is `perfect_hold`
## ticks longer with its punish window open (a reel of his own is lengthened, _reel_more; else
## the recovery's clock is held). A perfect roll earns the hold only when the blow then misses.
## A stream of hits (`stream`): own = his own stance block and break-out answer it, no shared
## brace; brace = the shared brace as poise through his own blows: a hit counts toward it while
## he tells or strikes, or recovers from a blow that landed clean on Rivet (a trade); a hit
## between blows is fair and wears his own stance block; in a window Rivet earned (a blow that
## was parried or hit nothing) the brace is down. Once up it glances all until Rivet defends.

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
## A perfect answer holds him open right now: from the tick it paid to the end of his recovery.
var opened: bool = false
## The tick Rivet's first hit landed in a window a perfect answer opened (the counter).
var counter_at: int = NEVER
var _owed: int = 0
var _at: int = NEVER
var _held: int = 0
var _k: float = 1.0
var _must_miss: bool = false
## Ticks of the parried reel's floor still to run.
var _reel: int = 0
## Blocks seen when his blow began; this recovery follows a blow that landed clean on Rivet.
var _blocked: int = 0
var _traded: bool = false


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
		opened = true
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
## True: no shared brace this tick (he answers a stream himself, or Rivet earned this window).
func step(f: BossFight, d: BossDefence = null, touched: bool = false) -> bool:
	if f.state != BossFight.State.RECOVER:
		won = false
		opened = false
		_traded = false
		if f.state in [BossFight.State.IDLE, BossFight.State.WINDUP]:
			_blocked = f.brain.blocked
	elif f.t <= 1 and f.attack.damage > 0.0:
		won = won or not f.landed  # he swung at nothing
		_traded = f.landed and not won and f.brain.blocked == _blocked  # it hit Rivet clean
	if _owed > 0 and f.now() > _at + 1:
		if f.state == BossFight.State.RECOVER and (f.t >= 2 or f.t < 0):
			if not (_must_miss and f.landed):
				paid += 1
				perfect_at = _at
				opened = true
				_held = 0 if _reel_more(f, _owed) else _owed
			_owed = 0
		elif f.state not in [BossFight.State.ACTIVE, BossFight.State.RECOVER]:
			_owed = 0
	if _held > 0 and f.state != BossFight.State.RECOVER:
		_held = 0
	elif _held > 0 and f.t >= 3:
		_held -= 1
		f.t -= 1  # the clock stands: the punish window stays open while he reels
	if touched and opened and counter_at < perfect_at:
		counter_at = f.now()
	if d != null:
		_reel_floor(f, d.turned)
	return stream or earned(f)


## Every boss reels boss_duel.json parried_s (0.6 s, the views' PARRIED_TICKS) from a timed
## parry: his recovery does not end inside it (a quick jab's is 0.25 s), so no new tell begins
## while a view still draws him parried. A longer recovery or a reel of his own (the King's
## stagger) is not touched; a perfect parry's hold comes on top (not counted toward the floor).
func _reel_floor(f: BossFight, turned: int) -> void:
	if f.state != BossFight.State.RECOVER or f.attack == null:
		_reel = 0
		return
	if turned == f.now():
		_reel = row.parried
	_reel = maxi(_reel - (0 if _held > 0 else 1), 0)
	if _reel > 0 and f.t >= f.attack.recovery - 1:
		f.t -= 1


## The window Rivet earned: the punish window of a blow that was parried or hit nothing, and
## his reel.
func earned(f: BossFight) -> bool:
	var open: bool = f.t < 0 or (f.attack != null and f.t <= f.attack.punish)
	return won and f.state == BossFight.State.RECOVER and open


## A contact counts toward the shared brace: Rivet hit him through his tell or his strike, or
## in the recovery of a blow that had just landed clean on Rivet (round 2: Krump's shield eats
## a presser's other hits, so trades in his recoveries were all the presser dealt, uncounted).
func counts(f: BossFight) -> bool:
	return f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE] or _traded


## Rivet's unbraced hit wears the boss's own stance block (BossStance), as in his lane: always
## when he answers a stream himself, else between his blows and in a window Rivet earned.
func his_stance(f: BossFight) -> bool:
	return stream or earned(f) or not counts(f)


## The bots: this boss answers a perfect parry himself, so there is no shared opening to play
## for (no roll into the blow, a block is an answer again).
static func answers(d: BossDefence) -> bool:
	return d != null and d.own != null and d.own.perfect


## BossFight.daze: a braced boss shrugs a stun. Under the stack he can still drop his own tell
## (his script's daze(0) when Rivet has left the blow): the brace never pins him to a swing at
## empty ground.
static func shrugs(f: BossFight, ticks: int) -> bool:
	var d: BossDefence = f.brain.defence if f.brain != null else null
	return d != null and d.braced and (ticks > 0 or d.own == null)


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
	if f.moves is KronkMoves or TorqueReel.begins(f, ticks):  # Torque: his reel (round 4)
		f.t -= ticks
		return true
	return false


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_owed)
	out.put_32(_held)
	out.put_32(_at)
	out.put_32(_reel)
	out.put_8(int(_traded))
