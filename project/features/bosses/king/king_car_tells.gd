class_name KingCarTells
extends RefCounted
## n38 gap 1, the throne-car (render only, on the fight's ticks, no RNG; --boss-brain): with the
## floor zones off the car must tell its blows with its own body. Verified in the base: the hood
## cannon only swivelled onto the aim (it does that between blows too), so a coin shot or the wide
## volley was told by nothing; the spin by nothing; only the ram rocked back. Now:
## - a coin row: the cannon recoils into its mount through the tell (RECOIL_M), its muzzle glows
##   amber from a spark to a fat glow, and pulses once the aim is set; at the shot a flash;
## - the spin: the car rocks on its wheels, faster and wider as the tell runs (the engine winds up).

const AMBER: Color = Color("#F29A2E")
const AMBER_HI: Color = Color("#FFD27A")
const RECOIL_M: float = 0.35
const GLOW_MIN_PX: float = 4.0
const GLOW_MAX_PX: float = 20.0
const PULSE_RATE: float = 0.9
const FLASH_PX: float = 24.0
## The spin's wind-up rock (px at the tell's end) and its rate (rad per tick, at the end).
const ROCK_PX: float = 9.0
const ROCK_RATE: float = 0.9


## The coin row being told or fired from the cannon now (null: none).
static func coin_row(f: BossFight) -> BossAttack:
	var a: BossAttack = f.attack
	if a == null or KingPoses.coin_half(a) < 0.0 or not KingBeats.riding(f):
		return null
	if not KingFooting.armed(f):  # the flag-off fight is drawn as it always was
		return null
	return a if f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE] else null


## How far the barrel slides back into its mount (0..1 of RECOIL_M) through the tell.
static func recoil_k(f: BossFight) -> float:
	var a: BossAttack = coin_row(f)
	if a == null or f.state != BossFight.State.WINDUP:
		return 0.0
	return smoothstep(0.0, 1.0, float(f.t) / float(maxi(a.windup, 1)))


## The barrel's ends drawn back along the barrel (`a` its unit direction, `l` the car's px length).
static func recoiled(tip: Vector2, a: Vector2, l: float, f: BossFight) -> Vector2:
	return tip - a * recoil_k(f) * RECOIL_M * l / KingBodyView.CAR_LEN_M


## The muzzle's glow at `tip` (car-local px) through a coin tell; a flash as it fires.
static func muzzle(ci: CanvasItem, tip: Vector2, f: BossFight) -> void:
	var a: BossAttack = coin_row(f)
	if a == null:
		return
	if f.state == BossFight.State.ACTIVE:
		var fk: float = 1.0 - float(f.t) / float(maxi(a.active, 1))
		ci.draw_circle(tip, FLASH_PX * fk, Color(AMBER_HI, fk))
		return
	var k: float = float(f.t) / float(maxi(a.windup, 1))
	var r: float = lerpf(GLOW_MIN_PX, GLOW_MAX_PX, k)
	var km: KingMoves = f.moves as KingMoves
	if km != null and f.t >= km.track.lock_at(a):  # set: it pulses
		r *= 1.0 + 0.25 * sin(float(f.t) * PULSE_RATE)
	ci.draw_circle(tip, r * 1.7, Color(AMBER, 0.35))
	ci.draw_circle(tip, r + 2.5, BossView.INK_INK)  # an ink rim: amber on a gold barrel reads only so
	ci.draw_circle(tip, r, AMBER)
	ci.draw_circle(tip, r * 0.45, AMBER_HI)


## The spin's wind-up: the car rocks across its heading (screen px offset), harder as it nears.
static func spin_rock(f: BossFight) -> Vector2:
	var km: KingMoves = f.moves as KingMoves
	var spin: StringName = km.duel.spin if km != null and km.duel != null else &""
	var a: BossAttack = f.attack
	if a == null or a.id != spin or spin == &"" or f.state != BossFight.State.WINDUP:
		return Vector2.ZERO
	var k: float = float(f.t) / float(maxi(a.windup, 1))
	var side: Vector2 = KingBeats.car_dir(f).orthogonal()
	return side * sin(float(f.t) * ROCK_RATE * (0.5 + k)) * ROCK_PX * k
