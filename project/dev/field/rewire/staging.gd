extends RefCounted
## Actor paths in world metres. Keep the staging separate from camera zoom.
const UNIT: float = 66.
const TILT: float = .442
const STAGE = RewireClock09.Stage


static func _coords(cell: Vector2i) -> Vector3:
	var p: Vector2 = RewireCircuit09.cell(cell) - RewireCircuit09.ORIGIN
	return Vector3(p.x / UNIT, 0., p.y / (UNIT * sin(TILT)))


static func place(
	d: RewireClock09, courier: RewireCourier09, dealer: RewireDealer09, calm: bool
) -> Vector2:
	var g: RewireGrid09 = d.grid
	dealer.position = _coords(g.house)
	if moving_foe(d, calm):
		var progress: float = smoothstep(0., 18., d.age - d.contact)
		dealer.position = _coords(g.contact).lerp(dealer.position, progress)
		dealer.position.y = .307 * sin(progress * PI)
	if d.stage in [STAGE.DRAW, STAGE.DRAFT] and not calm:
		var t: float = smoothstep(0., 25., d.age)
		if d.stage != STAGE.DRAW or d.turn not in [3, 5, 7, 9]:
			if t < 1. and g.slide.size() > 1:
				var progress: float = t * (g.slide.size() - 1)
				var j: int = floori(progress)
				var a: Vector3 = _coords(g.slide[j])
				dealer.position = a.lerp(_coords(g.slide[j + 1]), progress - j)
	courier.anchor = _coords(g.hero)
	courier.stride = 0.
	if d.stage == STAGE.STEP and not calm:
		var step: float = d.age / float(g.STRIDE)
		var i: int = floori(step)
		var p: Vector3 = _coords(g.track[i])
		var q: Vector3 = _coords(g.track[i + 1])
		courier.anchor = p.lerp(q, smoothstep(0., 1., step - i))
		courier.stride = step
	var spread: float = _spread(courier.anchor, dealer.position)
	courier.anchor.x -= spread
	dealer.position.x += spread
	if d.stage == STAGE.END:
		spread *= 0. if calm else 1. - smoothstep(0., 33., d.age)
		_tableau(d, courier, dealer, calm)
	courier.target = dealer.position
	if moving_foe(d, calm):
		var follow: float = smoothstep(17., 30., d.age - d.contact)
		courier.target = _coords(g.contact).lerp(_coords(g.house), follow)
		courier.target.x += spread
	dealer.direction = clampf((courier.anchor.x - dealer.position.x) * .56, -1., 1.)
	return Vector2(spread * UNIT, 0.)


## Cheat each figure toward the edge of its own tile when the projected
## silhouettes would stack. Interpolate between ranks so a step never snaps.
## The contact rings stay centered on the unmodified board coordinates.
static func _spread(a: Vector3, b: Vector3) -> float:
	var delta: Vector3 = b - a
	var dx: float = delta.x * UNIT / RewireCircuit09.SIZE.x
	var height: float = absf(delta.z * sin(TILT) * UNIT)
	var overlap: float = 1. - smoothstep(110., 191., height)
	var side: float = signf(dx) * .172 * (1. - smoothstep(1., 2., absf(dx)))
	return lerpf(.463, side, smoothstep(0., 1., absf(dx))) * overlap


# Give the winner and the wreck separate silhouettes. The dealer and its
# loose parts stay on the last hex unless the safe has to take centre stage.
static func _tableau(
	d: RewireClock09, courier: RewireCourier09, dealer: RewireDealer09, calm: bool
) -> void:
	var vault_win: bool = d.vault >= 3 and d.hp > 0
	var slide: float = 1. if calm else smoothstep(0., 33., d.age)
	var sign_x: float = 1. if courier.anchor.x <= dealer.position.x else -1.
	if vault_win:
		var b := Vector3(sign_x * 2.71, 0., .61)
		dealer.position = dealer.position.lerp(b, slide)
		var a := Vector3(-sign_x * 2.71, 0., .61)
		courier.anchor = courier.anchor.lerp(a, slide)
	else:
		var landing: Vector3 = dealer.position + Vector3(-sign_x * 3.14, 0., .13)
		courier.anchor = courier.anchor.lerp(landing, slide)
	courier.stride = 2. * slide


static func moving_foe(d: RewireClock09, calm: bool) -> bool:
	return (
		d.stage == STAGE.PLAY and d.age >= d.contact and d.grid.contact != d.grid.EMPTY and not calm
	)
