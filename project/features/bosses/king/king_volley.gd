class_name KingVolley
extends RefCounted
## The coins in flight while the King's coin toss is out (render only, no RNG): COINS of them,
## staggered over LAUNCH_SPREAD of the window, scattered by R2 (1/g, 1/g^2) (it10).

const COINS: int = 48
const LAUNCH_SPREAD: float = 0.45
const R2_A1: float = 0.7548777
const R2_A2: float = 0.5698403
const GOLD_HI: Color = Color("#F6D678")


## Separate R2 increments keep the coin fan from collapsing into one diagonal.
static func draw(ci: CanvasItem, fight: BossFight) -> void:
	var a: BossAttack = fight.attack
	var half: float = KingPoses.coin_half(a) if fight.state == BossFight.State.ACTIVE else -1.0
	if half < 0.0:
		return
	var k: float = float(fight.t) / float(maxi(a.active, 1))
	var from: Vector2 = _muzzle(fight)
	var span: float = maxf(a.range_m - from.distance_to(fight.origin), 0.5)
	var discs: KingDiscs = KingDiscs.new()
	for i: int in COINS:
		var u: float = fposmod(0.5 + float(i) * R2_A1, 1.0)
		var v: float = fposmod(0.5 + float(i) * R2_A2, 1.0)
		var launch: float = LAUNCH_SPREAD * fposmod(float(i) * 0.618034, 1.0)
		var fly: float = clampf((k - launch) / (1.0 - launch), 0.0, 1.0)
		if fly <= 0.0:
			continue
		var reach: float = fly * (0.35 + 0.65 * sqrt(v))
		var dir: Vector2 = fight.aim.rotated(-half + 2.0 * half * u)
		var at: Vector2 = BossView.ink_px(from + dir * span * reach)
		discs.add(at, 5.0, BossView.INK_INK)
		discs.add(at, 3.8, KingBodyView.GOLD)
		discs.add(at + Vector2(-1.2, -1.2), 1.4, GOLD_HI)
	discs.draw(ci)


## Where they leave him (metres): on the car the hood cannon's muzzle, not its middle.
static func _muzzle(fight: BossFight) -> Vector2:
	if not KingBeats.riding(fight):
		return fight.origin
	var heading: Vector2 = KingBeats.car_dir(fight)
	var mount: Vector2 = heading * KingCarWalls.mount_k() + fight.aim * 0.22
	return fight.body.pos + mount * KingBodyView.CAR_LEN_M
