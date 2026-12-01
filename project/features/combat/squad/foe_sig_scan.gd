class_name FoeSigScan
extends RefCounted
## n35 coverage V3: the sentry's watch. Between bursts its head sweeps a watch arc (`scan_deg`
## either side of its post) at its own turn rate, and it starts its tell only once Rivet stands in
## its beam (`beam_deg` either side of where it looks). The post leans toward Rivet at `post_deg_s`,
## so the blind side buys time, not safety. A player reads the sweeping head and crosses behind it.
## On through `--foe-sig` like the other signatures; off, FoeTurret aims once it holds a token.

var _post: Vector2 = Vector2.ZERO
var _dir: float = 1.0


static func active(arch: EnemyRoster.Archetype, roster: EnemyRoster) -> bool:
	return arch.sig != null and arch.sig.kind == &"scan" and FoeSig.on(roster, arch.id)


## Turns the head one tick along the watch; true when Rivet at `rivet` is in the beam.
func watch(e: EnemyAgent, h: Fighter, rivet: Vector2, sig: FoeSigRow) -> bool:
	var to: Vector2 = h.pos.direction_to(rivet)
	if _post == Vector2.ZERO:
		_post = h.facing
	var lean: float = clampf(_post.angle_to(to), -sig.post_rad_per_tick, sig.post_rad_per_tick)
	_post = _post.rotated(lean)
	var off: float = _post.angle_to(e.facing)
	if absf(off) >= sig.scan_rad:
		_dir = -signf(off)
	EnemyMotor.turn_toward(e, e.facing.rotated(_dir * PI * 0.5))
	h.facing = e.facing
	return absf(e.facing.angle_to(to)) <= sig.beam_rad
