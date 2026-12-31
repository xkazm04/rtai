class_name DamageNumberFeed
extends RefCounted
## n36 hudfx: the damage numbers as data (DamageNumbers draws them). One number per hit, in the
## game's hp units; a stream (the Gatling, the flamer, a chainsaw's bites) on one victim inside
## MERGE_TICKS of its last hit adds to the live number instead of throwing another; a kill turns
## the number into the kill pop (a one-hit kill shows only that). Size grows with the amount on a
## log scale, clamped; the hit's scale (armour x type, CombatArena.damaged `k`) rates it with the
## n35 TypeHint read (EFFECTIVE / NORMAL / POOR). Ticks are the stage's: a hit-stop holds them.


class Number:
	extends RefCounted
	var victim_id: int = 0
	var total: float = 0.0
	var rate: int = TypeHint.NORMAL
	var kill: bool = false
	var born: int = 0
	var last: int = 0
	## Where it was thrown from: the victim's chest in the rigs' world px (DamageNumbers sets it).
	var anchor: Vector2 = Vector2.ZERO
	## -1 thrown to the left, 1 to the right.
	var side: float = 1.0
	var hits: int = 0


## A hit on a victim whose number was last fed this many ticks ago or fewer merges into it.
const MERGE_TICKS: int = 14
## A number lives this long after its last hit (a kill pop a little longer).
const LIFE_TICKS: int = 42
const KILL_LIFE_TICKS: int = 54
## Font px: BASE_PX + PER_DECADE_PX per decade of hp (log10(1 + amount)), clamped.
const BASE_PX: float = 16.0
const PER_DECADE_PX: float = 10.0
const MIN_PX: float = 13.0
## UX-14: on handheld rows the floor is 16 px (a cap of about 12 px at 1280x800, Valve's
## recommendation; 13 px sat at the 9 px floor).
const COMPACT_MIN_PX: float = 16.0
const MAX_PX: float = 44.0
const KILL_K: float = 1.45
const EFFECTIVE_K: float = 1.15
const POOR_K: float = 0.82
## At most this many numbers alive (the oldest goes first): a Gatling on a horde stays readable.
const MAX_LIVE: int = 24

var live: Array[Number] = []
var _thrown: int = 0


## Feeds one hit of `amount` hp (scale `k`) on `victim_id` at `tick`; returns the number it went
## to (a merged one or a new one).
func add(victim_id: int, amount: float, k: float, kill: bool, tick: int) -> Number:
	var n: Number = _merging(victim_id, tick)
	if n == null:
		n = Number.new()
		n.victim_id = victim_id
		n.born = tick
		_thrown += 1
		n.side = 1.0 if _thrown % 2 == 0 else -1.0
		live.append(n)
		if live.size() > MAX_LIVE:
			live.remove_at(0)
	n.total += amount
	n.rate = rate_of(k)
	n.kill = n.kill or kill
	n.last = tick
	n.hits += 1
	return n


## Drops the numbers whose life ran out by `tick`.
func step(tick: int) -> void:
	for i: int in range(live.size() - 1, -1, -1):
		if age_k(live[i], tick) >= 1.0:
			live.remove_at(i)


## 0 on the number's last hit, 1 when it is gone.
static func age_k(n: Number, tick: int) -> float:
	var life: int = KILL_LIFE_TICKS if n.kill else LIFE_TICKS
	return clampf(float(tick - n.last) / float(life), 0.0, 1.0)


static func rate_of(k: float) -> int:
	return TypeHint.rate(k, false)


## The font px of `amount` hp at `rate`, a kill pop bigger.
static func font_px(amount: float, rate: int, kill: bool) -> float:
	var px: float = BASE_PX + PER_DECADE_PX * log(1.0 + maxf(amount, 0.0)) / log(10.0)
	if rate == TypeHint.EFFECTIVE:
		px *= EFFECTIVE_K
	elif rate == TypeHint.POOR:
		px *= POOR_K
	if kill:
		px *= KILL_K
	return clampf(px, min_px(), MAX_PX * (KILL_K if kill else 1.0))


static func min_px() -> float:
	return COMPACT_MIN_PX if DeviceProfile.shared().is_handheld() else MIN_PX


## The shown text in hp units: one decimal under 10 (trailing .0 dropped, never "0"), whole above.
static func text_of(amount: float) -> String:
	if amount >= 9.95:
		return str(roundi(amount))
	var tenths: int = maxi(roundi(amount * 10.0), 1)
	var whole: int = floori(tenths / 10.0)
	if tenths % 10 == 0:
		return str(whole)
	return "%d.%d" % [whole, tenths % 10]


## n45 (--wanted-sign-n45): the same amount written in tenths of an hp, whole: 0.5 is "5".
static func whole_of(amount: float) -> String:
	return str(maxi(roundi(amount * 10.0), 1))


func _merging(victim_id: int, tick: int) -> Number:
	for i: int in range(live.size() - 1, -1, -1):
		var n: Number = live[i]
		if n.victim_id == victim_id and not n.kill and tick - n.last <= MERGE_TICKS:
			return n
	return null
