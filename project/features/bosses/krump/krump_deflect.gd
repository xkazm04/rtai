class_name KrumpDeflect
extends RefCounted
## The general bats a point-blank gun aside (krump.json `fence.deflect`, --boss-brain, n38; the
## owner's answer to the gun-hugger). Rivet fires from within `reach_m` of his front (the stage's
## shot count rose this tick: a player's gun and a bot's alike; a point-blank round still lands,
## it is out of the muzzle and into him inside one tick), or a round of Rivet's from that close
## would reach him next tick: his blade bats the gun aside. Rivet's rounds still that close are
## knocked away, his gun is off line (it cannot fire for `jam_s`), the blade covers the general's
## front for `cover_s` (KrumpFence.parry_left: sparks, the parry pose) and Rivet is open: the
## picker's riposte cut (it punishes `whiff`) comes at once. Once per `cd_s`; never in the middle
## of his own blow or a hop. Sim state: hashed through KrumpMoves.write_state (only while on).

const OPENING: StringName = &"whiff"
## Rivet is in front of him: the cosine of the half-angle of his front.
const FRONT_DOT: float = 0.3

var count: int = 0
var _cfg: Dictionary = {}
var _ready: int = 0


func setup(cfg: Dictionary) -> void:
	_cfg = cfg


func on() -> bool:
	return not _cfg.is_empty()


## Once per tick after the fight stepped (KrumpHook); `fired`: Rivet fired this tick. True = he
## batted the gun aside this tick.
func step(arena: CombatArena, f: BossFight, fence: KrumpFence, fired: bool) -> bool:
	if not on() or f.brain == null or f.now() < _ready or fence.dodge_left > 0:
		return false
	if f.state != BossFight.State.IDLE and f.state != BossFight.State.RECOVER:
		return false
	var s: Shot = point_blank(arena, f.body)
	if s == null and not (fired and close(arena.rivet.pos, f.body)):
		return false
	for r: Shot in arena.shots:
		if (
			r.from_rivet
			and r.origin.distance_to(f.body.pos) <= BossAttack.opt(_cfg, "reach_m", 0.0)
		):
			knock(r, f.body)
	if arena.gun != null:
		var jam: int = BossAttack.ticks(BossAttack.opt(_cfg, "jam_s", 0.5))
		arena.gun.trigger.cooldown = maxi(arena.gun.trigger.cooldown, jam)
	fence.parry_left = maxi(BossAttack.ticks(BossAttack.opt(_cfg, "cover_s", 0.3)), 1)
	fence.clash_tick = f.now()
	f.brain.open(OPENING)
	_ready = f.now() + BossAttack.ticks(BossAttack.opt(_cfg, "cd_s", 3.0))
	count += 1
	return true


## `at` (Rivet) stands within reach_m of `body`'s front.
func close(at: Vector2, body: Fighter) -> bool:
	var from: Vector2 = at - body.pos
	if from.length() > BossAttack.opt(_cfg, "reach_m", 0.0) or from.length() < 0.01:
		return false
	return body.facing.dot(from.normalized()) > FRONT_DOT


## A round of Rivet's fired from within reach_m of `body`'s front that meets it next tick.
func point_blank(arena: CombatArena, body: Fighter) -> Shot:
	var reach: float = BossAttack.opt(_cfg, "reach_m", 0.0)
	for s: Shot in arena.shots:
		if not s.from_rivet or s.origin.distance_to(body.pos) > reach:
			continue
		var to: Vector2 = s.pos + s.vel * SimClock.TICK_DT
		var near: bool = s.pos.distance_to(body.pos) <= body.radius_m
		if (
			not near
			and Geometry2D.segment_intersects_circle(s.pos, to, body.pos, body.radius_m) < 0.0
		):
			continue
		if close(s.origin, body):
			return s
	return null


## The round is batted off line: spent where the blade met it, harmless.
static func knock(s: Shot, body: Fighter) -> void:
	s.pos = body.pos + (s.pos - body.pos).limit_length(body.radius_m + 0.3)
	s.vel = Vector2.ZERO
	s.from_rivet = false
	s.weapon = KrumpShield.ROUND
	s.spec = null
	s.damage = 0.0
	s.left_m = 0.0


func write_state(out: StreamPeerBuffer) -> void:
	if not on():
		return
	out.put_32(count)
	out.put_32(_ready)
