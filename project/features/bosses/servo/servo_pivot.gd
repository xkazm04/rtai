class_name ServoPivot
extends RefCounted
## n38 gap 2, the burst pivot (--boss-brain only, servo.json `duel.pivot`). Close in he turns at
## his standing 130 deg/s, and a Rivet who rolls or circles round to his flank could stay out of
## the cone a blow starts from for as long as he kept moving. Now, between blows, once Rivet is
## `deg` or more off his facing but still at his flank (not in the rear 120 degrees, which his snap
## blows answer: n38 c11), the outer pad fires: in `s` he whips round at `dps` on top of his
## turn and hops up to `hop_m` in or out to stand at `stand_m` from Rivet, and the next blow can
## start at once. Then `cd_s` before the next: he out-turns Rivet once, then has to commit. A pad a
## parry choked cannot fire it: after a parry his turn toward that side is his slow one.
## No `pivot` block: he turns as before.

var deg: float = 0.0
var dps: float = 0.0
var hop_m: float = 0.0
var stand_m: float = 0.0
var ticks: int = 0
var cd_ticks: int = 0
## Pivots fired (telemetry).
var count: int = 0
## The tick the running pivot began (render), and its turn's side (+1 = toward his left).
var began: int = -100000
var side: float = 0.0
var _left: int = 0
var _ready: int = 0
var _hop: Vector2 = Vector2.ZERO
## The last tick it stepped: a blow in between (a pick lands the moment Rivet is in his cone)
## ends the pivot there.
var _last: int = -2


static func from_row(duel: Dictionary) -> ServoPivot:
	var p: ServoPivot = ServoPivot.new()
	var row: Dictionary = BossAttack.opt_object(duel, "pivot")
	p.deg = BossAttack.opt(row, "deg", 0.0)
	p.dps = BossAttack.opt(row, "dps", 0.0)
	p.hop_m = BossAttack.opt(row, "hop_m", 0.0)
	p.stand_m = BossAttack.opt(row, "stand_m", 0.0)
	p.ticks = BossAttack.ticks(BossAttack.opt(row, "s", 0.0))
	p.cd_ticks = BossAttack.ticks(BossAttack.opt(row, "cd_s", 0.0))
	return p


func on() -> bool:
	return dps > 0.0 and ticks > 0


## One tick between blows close in (ServoDuel.stands, after the standing turn). True while a
## pivot moves him (the footwork sits it out).
func step(f: BossFight, read: BossRead) -> bool:
	if not on() or read.dist <= 0.01:
		return false
	var to: Vector2 = read.rel / read.dist
	_left = _left if f.now() == _last + 1 else 0
	_last = f.now()
	if _left <= 0:
		var off: float = f.body.facing.angle_to(to)
		if f.now() < _ready or absf(off) < deg_to_rad(deg) or read.behind:
			return false  # right behind him the snap blows answer (backhand, vault)
		if ServoStutter.of(f, signf(off)) > 0.0:
			return false  # n38 gap 4: the pad that would fire it is choked by a parry
		_start(f, read, off)
	_left -= 1
	f.body.facing = BossTurn.rotate(f.body.facing, to, dps)
	f.body.pos += _hop / float(ticks)
	return true


func _start(f: BossFight, read: BossRead, off: float) -> void:
	count += 1
	began = f.now()
	side = signf(off)
	_left = ticks
	_ready = f.now() + ticks + cd_ticks
	_hop = read.rel / read.dist * clampf(read.dist - stand_m, -hop_m, hop_m)


## 0..1 through the pivot `f`'s Servo is making now (render), 0 when none; the pad by `pad_of`.
static func of(f: BossFight) -> float:
	var p: ServoPivot = _of(f)
	if p == null or p.ticks <= 0:
		return 0.0
	var t: int = f.now() - p.began
	return 1.0 - float(t) / float(p.ticks) if t >= 0 and t < p.ticks else 0.0


## The pad that fires, blowing forward on the trailing side of the turn (+1 = ServoRig's side
## fwd.orthogonal(), the side a turn toward a positive angle trails).
static func pad_of(f: BossFight) -> float:
	var p: ServoPivot = _of(f)
	return p.side if p != null else 0.0


## How hard pad `s` blows for the pivot running now (render: ServoHover.wash), 0..1.
static func wash(f: BossFight, s: float) -> float:
	return of(f) if s != 0.0 and pad_of(f) == s else 0.0


static func _of(f: BossFight) -> ServoPivot:
	var m: ServoMoves = f.moves as ServoMoves
	return m.duel.answer.pivot if m != null and m.duel != null else null


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_left)
	out.put_32(_ready)
	out.put_float(_hop.x)
	out.put_float(_hop.y)
	out.put_32(count)
	out.put_32(_last)
