class_name KingCarLean
extends RefCounted
## n39 bossart round 2 (render only, --boss-poses, on the fight's ticks, no RNG): the throne-car
## tells its blows with its own body. The car is most of King's outline while he rides, and the
## pose meter said so: shunt against ram 0.17, spin against volley 0.14, with only his gesture to
## part them. Now the body LEANS a different way for each family (the roof and everything on it
## shift over the wheels through KingCarWalls.sway, as KingCarSway's springs already do, only
## further), struck in SET_TICKS and held, so the direction is there at 150 ms:
## - the ram squats BACK on its rear wheels and trembles (the engine held on the brake);
## - the shunt pitches FORWARD, nose down, and hops on its springs (body_px lifts the whole car);
## - the spin rolls from SIDE to SIDE, faster as it winds, then hangs out of the turn;
## - the cannon (a shot or the volley) kicks the body back AWAY from where the barrel points;
## - the gang's swat or leap heels it over TOWARD Rivet, the side they hang off; round 4: the
##   swat also slews the car broadside on him (slew), the leap sinks it on its springs.
## KingRiderTells poses the gang with it. ZERO with the flag off or off the car.

const SET_TICKS: float = 12.0
## Roof travel over the wheels (px on Ink's 48 px/m canvas: 36 is three quarters of a metre on
## a body 1.45 m tall). The first pass was 14-16 and the second 20-24: at the game's 32 px/m
## that is 10-16 px, lost under his bust.
const RAM_PX: float = 36.0
const RAM_SHAKE_PX: float = 4.0
const SHUNT_PX: float = 30.0
const SHUNT_HOP_PX: float = 28.0
const SHUNT_RATE: float = 0.42
const SPIN_PX: float = 32.0
const SPIN_RATE: float = 0.55
const CANNON_PX: float = 22.0
const GANG_PX: float = 24.0
## The wide volley against a single shot of the same cannon: the shot kicks this share.
const VOLLEY: StringName = &"coin_volley"
const SHOT_K: float = 0.5
## A parried blow or the counter-strike rocks the body away from Rivet (BossHurt), easing home.
const RECOIL_PX: float = 30.0
## The ram's engine held on the brake: how hard the tail smokes through its tell (KingBeats.smoke).
const RAM_SMOKE: float = 0.9
## The blow's lean stays through its strike and eases home over this share of the recovery.
const HOME_K: float = 0.5
## Round 4, the swat: the driver throws the car broadside, the running boards round to Rivet,
## this far at most (rad). It stood square through its tell (0.18 against the idle car by the
## meter): the gang's blow now turns the car's whole body, not only their chains.
const SWAT_YAW: float = 0.6
## Round 4, the leap: as the gang crouch to jump the body sinks on its springs under them (the
## roof drawn this much lower over the wheels, px), and springs up as they go. It shared most of
## its outline with a single shot (0.20): the shot kicks back, the leap sinks.
const LEAP: StringName = &"gang_leap"
const LEAP_SINK_PX: float = 20.0


## The family of the car blow being told, thrown or recovered from now (&"": none).
static func family(f: BossFight) -> StringName:
	if f == null or f.attack == null or not BossPoseFlag.on():
		return &""
	if not KingBeats.riding(f) or not KingFooting.armed(f):
		return &""
	if f.state not in [BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER]:
		return &""
	return KingBlowPoses.RIDE_STYLE.get(f.attack.id, &"")


## How far the pose is struck (0..1): up in SET_TICKS of the tell, held, home in the recovery.
static func set_k(f: BossFight) -> float:
	if f.state == BossFight.State.WINDUP:
		return smoothstep(0.0, SET_TICKS, float(f.t))
	if f.state == BossFight.State.ACTIVE:
		return 1.0
	var home: float = maxf(float(f.attack.recovery) * HOME_K, 1.0)
	return 1.0 - smoothstep(0.0, home, float(f.t))


## The roof's shift over the wheels (world px, added to KingCarSway's).
static func of(f: BossFight) -> Vector2:
	var thrown: float = maxf(BossHurt.recoil_k(f, null), BossHurt.counter_k(f))
	if thrown > 0.0 and KingBeats.riding(f):  # a turned blow rocks the whole car off Rivet
		return BossHurt.away(f, null) * RECOIL_PX * thrown
	var kind: StringName = family(f)
	if kind == &"":
		return Vector2.ZERO
	var nose: Vector2 = KingBeats.car_dir(f)
	var k: float = set_k(f)
	var live: bool = f.state != BossFight.State.WINDUP
	var t: float = float(f.t)
	match kind:
		&"ram":  # squat back and tremble; thrown forward into the charge
			var shake: Vector2 = nose.orthogonal() * sin(t * 2.1) * RAM_SHAKE_PX
			return nose * RAM_PX * 0.6 * k if live else (-nose * RAM_PX + shake) * k
		&"crush":  # the shunt: nose down, bouncing
			return nose * SHUNT_PX * k * (1.2 if live else 0.6 + 0.4 * _hop(f))
		&"sweep":  # the spin: side to side, then out of the turn
			var roll: float = 1.0 if live else sin(t * SPIN_RATE * (0.6 + wind_k(f)))
			return nose.orthogonal() * SPIN_PX * roll * k
		&"toss":  # the cannon kicks the body back off its aim, a single shot half as far
			var wide: float = 1.0 if f.attack.id == VOLLEY else SHOT_K
			return -f.aim * CANNON_PX * wide * k * (1.4 if live else 1.0)
	if f.attack.id == LEAP:  # r4: the gang loads its legs, the body sinks; they go, it springs
		return f.aim * GANG_PX * k + Vector2(0.0, LEAP_SINK_PX * k * (-0.6 if live else 1.0))
	return f.aim * GANG_PX * k  # the gang's blow: heeled over toward Rivet


## The car's drawn heading (`dir`, unit): through the swat it slews toward broadside on Rivet
## (the side the gang hangs off faces him), up in SET_TICKS, home in the recovery; else `dir`.
static func slew(f: BossFight, dir: Vector2) -> Vector2:
	if family(f) != &"decree" or f.attack.id != KingRiderTells.SWAT or f.aim == Vector2.ZERO:
		return dir
	var a: float = dir.angle_to(f.aim)  # rotating dir by t leaves a - t
	var to_side: float = absf(PI * 0.5 - absf(a))
	var way: float = signf(a) if absf(a) > PI * 0.5 else -signf(a)
	return dir.rotated((way if way != 0.0 else 1.0) * minf(SWAT_YAW, to_side) * set_k(f))


## The whole car's lift off the street (world px, up the screen): the shunt hops on its springs
## through the tell and drops as it goes.
static func body_px(f: BossFight) -> Vector2:
	if family(f) != &"crush" or f.state != BossFight.State.WINDUP:
		return Vector2.ZERO
	return Vector2(0.0, -SHUNT_HOP_PX * _hop(f) * set_k(f))


## How hard the tail pipes smoke now (0: not at all): the ram's tell, building.
static func exhaust(f: BossFight) -> float:
	if family(f) != &"ram" or f.state != BossFight.State.WINDUP:
		return 0.0
	return RAM_SMOKE * (0.4 + 0.6 * wind_k(f)) * set_k(f)


## 0..1 through the tell.
static func wind_k(f: BossFight) -> float:
	return clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0)


## The shunt's bounce (0 on the street .. 1 at the top), quicker as the tell runs out.
static func _hop(f: BossFight) -> float:
	return absf(sin(float(f.t) * SHUNT_RATE * (0.7 + 0.6 * wind_k(f))))
