class_name FoeSigSiege
extends RefCounted
## n35 coverage V3: the war machine's siege rhythm. It marches on Rivet for `march_s` with the
## cannon cold (the stomp still answers anyone inside its reach), then plants: it stands, swings
## the cannon onto him and fires once, and marches again after the recovery. A player reads walking
## as "close in or get behind it" and stopping as "the shell is coming". On through `--foe-sig` like
## the other signatures (enemies.json squad.signature); off, FoeWalker keeps its firing band.

enum Phase { MARCH, PLANT }

var phase: Phase = Phase.MARCH
var _left: int = -1
var _fired: bool = false


static func active(arch: EnemyRoster.Archetype, roster: EnemyRoster) -> bool:
	return arch.sig != null and arch.sig.kind == &"siege" and FoeSig.on(roster, arch.id)


## The walk this tick from `from` toward Rivet at `target`: the march heads at him; a plant stands.
func walk(sig: FoeSigRow, from: Vector2, target: Vector2, speed: float) -> Vector2:
	if _left < 0:
		_left = sig.march_ticks
	_left -= 1
	if phase == Phase.MARCH:
		if _left > 0 and from.distance_to(target) > sig.stop_m:
			return from.direction_to(target) * speed
		phase = Phase.PLANT
		_left = sig.plant_ticks
		_fired = false
	elif _fired or _left <= 0:
		phase = Phase.MARCH
		_left = sig.march_ticks
		return from.direction_to(target) * speed
	return Vector2.ZERO


## True while planted with no shell fired this plant: the cannon may start its tell.
func may_fire() -> bool:
	return phase == Phase.PLANT and not _fired


## The cannon's tell started: this plant's one shell.
func fired() -> void:
	_fired = true
