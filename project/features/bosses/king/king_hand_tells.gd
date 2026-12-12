class_name KingHandTells
extends RefCounted
## n38 gap 1 (render only, on the fight's ticks, no RNG; drawn by KingPlates): the blows on foot
## that his plates do not throw were told by the wind-up pose alone, the same pose as the plate jab,
## so with the zones off a 70 degree fan of coins out to 19 m looked like a jab at arm's length.
## - The coin toss: a fistful of coins gathers at his throwing hand through the tell, swirling in
##   tighter and more of them as it runs; still and fanned once his aim is set.
## - The decree blast: sound arcs grow from his megaphone along his aim (vermilion: danger), and
##   burst wide as he shouts. Both hang on his body, never on the floor.

const HAND_M: float = 4.2
const HAND_SIDE_M: float = 1.1
const COINS: int = 7
const SWIRL_M: float = 0.9
const SWIRL_RATE: float = 0.3
const COIN_PX: float = 5.5
const HEAD_M: float = 7.0
const ARCS: int = 3
const ARC_HALF: float = 0.6


static func draw(ci: CanvasItem, f: BossFight, at: Vector2) -> void:
	var a: BossAttack = f.attack
	if a == null or not f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
		return
	var span: int = a.windup if f.state == BossFight.State.WINDUP else a.active
	var k: float = float(f.t) / float(maxi(span, 1))
	match a.id:
		&"coin_toss":
			if f.state == BossFight.State.WINDUP:
				_gather(ci, f, at, k)
		&"decree_blast":
			_shout(ci, f, at, k if f.state == BossFight.State.WINDUP else 1.0 + k)


## The coins at his throwing hand: 1 to COINS of them, swirling in from SWIRL_M; set: fanned, still.
static func _gather(ci: CanvasItem, f: BossFight, at: Vector2, k: float) -> void:
	var p: float = BossView.INK_PX_PER_M
	var hand: Vector2 = at + f.aim.orthogonal() * HAND_SIDE_M * p
	hand += ViewMode.shared().lift_px(HAND_M)
	var n: int = 1 + mini(floori(k * float(COINS)), COINS - 1)
	var aimed: bool = f.t >= KingTrack.set_at(f)
	for i: int in n:
		var ang: float = TAU * float(i) / float(n)
		if aimed:
			ang = f.aim.angle() + (float(i) / float(maxi(n - 1, 1)) - 0.5) * 1.2
		else:
			ang += float(f.now()) * SWIRL_RATE
		var r: float = (0.25 if aimed else SWIRL_M * (1.0 - 0.7 * k)) * p
		var c: Vector2 = hand + Vector2(cos(ang), sin(ang) * 0.5) * r
		ci.draw_circle(c, COIN_PX + 1.5, BossView.INK_INK)
		ci.draw_circle(c, COIN_PX, KingSigns.GOLD)
		ci.draw_circle(c + Vector2(-1.3, -1.3), COIN_PX * 0.35, KingSigns.GOLD_HI)


## Sound arcs off his megaphone along the aim, growing through the tell (`k` past 1: the shout).
static func _shout(ci: CanvasItem, f: BossFight, at: Vector2, k: float) -> void:
	var p: float = BossView.INK_PX_PER_M
	var head: Vector2 = at + ViewMode.shared().lift_px(HEAD_M)
	var half: float = ARC_HALF * (1.0 + 0.5 * maxf(k - 1.0, 0.0))
	for i: int in ARCS:
		var r: float = (0.6 + 0.5 * float(i) + 0.6 * k) * p
		var alpha: float = clampf(k * 1.5 - float(i) * 0.3, 0.0, 1.0)
		var from: float = f.aim.angle() - half
		ci.draw_arc(head, r, from, from + 2.0 * half, 12, Color(BossView.INK_INK, alpha), 7.0)
		ci.draw_arc(head, r, from, from + 2.0 * half, 12, Color(BossView.INK_VERMILION, alpha), 4.0)
